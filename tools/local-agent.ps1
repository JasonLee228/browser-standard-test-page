# 보안 플러그인 연동 테스트용 가짜 로컬 에이전트.
#
# 국내 보안 플러그인(키보드보안, 인증서, DRM 에이전트 등)은 대부분 로컬 PC 에
# 상주하며 페이지 JS 가 http://localhost:<port> 나 ws://localhost:<port> 로
# 접속하는 방식이다. 이 스크립트가 그 에이전트 역할을 해서 index.html 의
# #bst__security-plugin 항목이 접속을 시도할 대상을 만든다.
#
#   GET /ping       JSON 응답 (CORS 허용)
#   GET /pixel.gif  1x1 GIF (CORS 와 무관한 접속 확인용)
#   /ws             WebSocket echo
#
# 실행: powershell -ExecutionPolicy Bypass -File tools\local-agent.ps1 [-Port 18080]
# 관리자 권한은 필요 없다. 대신 HttpListener 는 localhost 접두사로만 열리므로
# 127.0.0.1 로 접속하면 거부될 수 있다. 종료는 Ctrl+C.

param([int]$Port = 18080)

$ErrorActionPreference = 'Stop'

$gif = [Convert]::FromBase64String('R0lGODlhAQABAIAAAP///wAAACH5BAEAAAAALAAAAAABAAEAAAICRAEAOw==')
$utf8 = [System.Text.UTF8Encoding]::new($false)
$none = [System.Threading.CancellationToken]::None

function Send-Body($Response, [byte[]]$Body, [string]$ContentType) {
    $Response.ContentType = $ContentType
    $Response.ContentLength64 = $Body.Length
    $Response.OutputStream.Write($Body, 0, $Body.Length)
    $Response.Close()
}

# shortcut: WebSocket 연결 하나가 열려 있는 동안 다른 요청은 대기한다. 테스트
# 페이지는 연결을 바로 닫으므로 충분하다. 동시 접속이 필요해지면 runspace 로 나눈다.
function Invoke-Echo($Context) {
    # $null 은 string 인자로 넘기면 "" 로 바뀌어 거부된다.
    $ws = $Context.AcceptWebSocketAsync([NullString]::Value).GetAwaiter().GetResult().WebSocket
    $buf = New-Object byte[] 4096
    while ($ws.State -eq 'Open') {
        $r = $ws.ReceiveAsync([ArraySegment[byte]]::new($buf), $none).GetAwaiter().GetResult()
        if ($r.MessageType -eq 'Close') {
            $ws.CloseAsync('NormalClosure', '', $none).Wait()
            break
        }
        Write-Host ('    ws 수신: ' + $utf8.GetString($buf, 0, $r.Count))
        $ws.SendAsync([ArraySegment[byte]]::new($buf, 0, $r.Count), $r.MessageType, $r.EndOfMessage, $none).Wait()
    }
}

$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "로컬 에이전트 대기 중: http://localhost:$Port/  (종료: Ctrl+C)"

try {
    while ($true) {
        # GetContext() 는 Ctrl+C 로 끊기지 않아 짧게 기다리며 반복한다.
        $pending = $listener.GetContextAsync()
        while (-not $pending.Wait(500)) {}
        $ctx = $pending.Result
        $req = $ctx.Request
        $res = $ctx.Response
        $origin = $req.Headers['Origin']
        Write-Host ('[{0:HH:mm:ss}] {1} {2}  Origin={3}  From={4}' -f (Get-Date), $req.HttpMethod, $req.Url.PathAndQuery, $origin, $req.RemoteEndPoint)

        try {
            if ($req.IsWebSocketRequest -and $req.Url.AbsolutePath -eq '/ws') {
                Invoke-Echo $ctx
                continue
            }

            $res.Headers['Access-Control-Allow-Origin'] = '*'
            # Chrome 의 Private Network Access 사전 요청(preflight)이 이 헤더를 확인한다.
            $res.Headers['Access-Control-Allow-Private-Network'] = 'true'

            switch ($req.Url.AbsolutePath) {
                { $req.HttpMethod -eq 'OPTIONS' } {
                    $res.Headers['Access-Control-Allow-Methods'] = 'GET, OPTIONS'
                    $res.Headers['Access-Control-Allow-Headers'] = '*'
                    $res.StatusCode = 204
                    $res.Close()
                    break
                }
                '/ping' {
                    $json = @{
                        agent         = 'html-test-page local-agent'
                        version       = '1.0'
                        time          = (Get-Date).ToString('o')
                        requestOrigin = $origin
                    } | ConvertTo-Json -Compress
                    Send-Body $res $utf8.GetBytes($json) 'application/json; charset=utf-8'
                    break
                }
                '/pixel.gif' {
                    Send-Body $res $gif 'image/gif'
                    break
                }
                default {
                    $res.StatusCode = 404
                    $res.Close()
                }
            }
        } catch {
            Write-Host ('    처리 오류: ' + $_.Exception.Message)
            $res.Abort()
        }
    }
} finally {
    $listener.Stop()
    $listener.Close()
}
