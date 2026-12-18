param([Parameter(Mandatory=$true)][string]$Server,[string]$Certificate,[string]$ProjectRoot,[PSCredential]$Credential,[string]$VersionCode)
$ErrorActionPreference='Stop'
if($PSVersionTable.PSVersion.Major -lt 7){throw 'Запустите импорт через PowerShell 7: pwsh -File Import-Content.ps1'}
if(!$ProjectRoot){$ProjectRoot=Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent}
if(!$Credential){$Credential=Get-Credential -Message 'Учётная запись администратора контента'}
$bundle=Get-Content (Join-Path $PSScriptRoot 'catalogue.json') -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
if($VersionCode){$bundle.code=$VersionCode}
$handler=[Net.Http.SocketsHttpHandler]::new()
if($Certificate){
    $certificateObject=[Security.Cryptography.X509Certificates.X509Certificate2]::CreateFromPem([IO.File]::ReadAllText((Resolve-Path $Certificate)))
    $policy=[Security.Cryptography.X509Certificates.X509ChainPolicy]::new()
    $policy.TrustMode=[Security.Cryptography.X509Certificates.X509ChainTrustMode]::CustomRootTrust
    $policy.CustomTrustStore.Add($certificateObject) | Out-Null
    $policy.RevocationMode=[Security.Cryptography.X509Certificates.X509RevocationMode]::NoCheck
    $handler.SslOptions.CertificateChainPolicy=$policy
}
$client=[Net.Http.HttpClient]::new($handler)
$client.Timeout=[TimeSpan]::FromSeconds(60)
function Request([string]$Path,[string]$Method='GET',$Body=$null){
    $message=[Net.Http.HttpRequestMessage]::new([Net.Http.HttpMethod]::new($Method),"$($Server.TrimEnd('/'))$Path")
    if($script:token){$message.Headers.Authorization=[Net.Http.Headers.AuthenticationHeaderValue]::new('Bearer',$script:token)}
    if($null -ne $Body){$message.Content=[Net.Http.StringContent]::new(($Body|ConvertTo-Json -Depth 50 -Compress),[Text.Encoding]::UTF8,'application/json')}
    try{
        $response=$client.SendAsync($message).GetAwaiter().GetResult()
        try{
            $text=$response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
            if(!$response.IsSuccessStatusCode){throw "Сервер отклонил $Path ($([int]$response.StatusCode)): $text"}
            if($text){$text|ConvertFrom-Json}
        }finally{$response.Dispose()}
    }finally{$message.Dispose()}
}
$uri=[Uri]$Server
if($uri.Scheme -ne 'https'){throw 'Требуется HTTPS'}
$login=Request '/api/auth/login' 'POST' @{email=$Credential.UserName;password=$Credential.GetNetworkCredential().Password}
$script:token=$login.accessToken
$created=$null
try {
    $created=Request '/api/admin/content' 'POST' @{code=$bundle.code;description=$bundle.description}
    $version=$created.id
    $mapping=@{}
    foreach($collection in $bundle.records.Keys){foreach($record in $bundle.records[$collection]){
        if($collection -ne 'studyItems' -and $record.ContainsKey('id')){$mapping[[string]$record.id]=[Guid]::NewGuid().ToString()}
    }}
    foreach($media in $bundle.media){
        $asset=[string]$media.asset
        if($asset.StartsWith('package:')){$root=$PSScriptRoot;$relative=$asset.Substring(8)}else{$root=$ProjectRoot;$relative=$asset}
        $root=[IO.Path]::GetFullPath($root)
        $path=[IO.Path]::GetFullPath((Join-Path $root $relative))
        if(!$path.StartsWith($root+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)){throw 'Некорректный путь учебного файла'}
        $uploaded=Request "/api/admin/content/$version/upload" 'POST' @{kind=$media.kind;mimeType=$media.mimeType;sourceUrl=$media.sourceUrl;
            license=$media.license;attribution=$media.attribution;data=[Convert]::ToBase64String([IO.File]::ReadAllBytes($path))}
        $mapping[[string]$media.key]=$uploaded.id
    }
    $order=@('studyItems','words','characters','wordExamples','wordCategoryLinks','wordCharacters','wordMedia','tasks','options','tokens','acceptedAnswers','taskMedia','lessons','lessonWords','lessonTasks','tests','sections','testTasks')
    foreach($collection in $order){foreach($source in $bundle.records[$collection]){
        $record=@{}
        foreach($key in $source.Keys){
            $value=$source[$key]
            if($key -eq 'content_version_id'){$value=$version}
            elseif(($key -eq 'id' -or $key.EndsWith('_id')) -and $null -ne $value -and $mapping.ContainsKey([string]$value)){$value=$mapping[[string]$value]}
            $record[$key]=$value
        }
        Request "/api/admin/content/$version/$collection" 'PUT' $record | Out-Null
    }}
    Request "/api/admin/content/$version/validate" 'POST' | Out-Null
    $published=Request "/api/admin/content/$version/publish" 'POST'
    [PSCustomObject]@{VersionId=$version;Code=$bundle.code;Published=$published.published;Sha256=$published.sha256}
} catch {
    if($created){try{Request "/api/admin/content/$($created.id)" 'DELETE' | Out-Null}catch{}}
    throw
} finally {
    if($login.refreshToken){try{Request '/api/auth/logout' 'POST' @{refreshToken=$login.refreshToken}|Out-Null}catch{}}
    $script:token=$null
    $client.Dispose()
}
