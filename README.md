# browser-standard-test-page

브라우저 표준 테스트 페이지(Browser Standard Test Page)입니다.

- 저장소: [JasonLee228/browser-standard-test-page](https://github.com/JasonLee228/browser-standard-test-page)
- 페이지: <https://jasonlee228.github.io/browser-standard-test-page/>

브라우저와 원격 브라우저 격리(RBI, Remote Browser Isolation) 환경에서 HTML 페이지의
표준 동작과 정책(클립보드, 키보드, 우클릭, 인쇄, 다운로드, 업로드, 팝업, 사이트 이동
등)을 확인하기 위한 테스트 페이지입니다.

원본 [mainmethod0126/html-test-page](https://github.com/mainmethod0126/html-test-page)
(Copyright (c) 2024 WooSub Shin (mainmethod0126), MIT License)를 바탕으로 동작
확인용 섹션을 추가한 사본이며, 공개 저장소와 GitHub Pages 정적 호스팅에 맞게
정리한 버전입니다.

## GitHub Pages 배포

1. 사이트 파일은 저장소 루트에 있습니다.
2. 저장소 Settings → Pages 에서 배포 브랜치 `main`, 폴더 `/ (root)` 를 지정합니다.
3. 배포 주소는 <https://jasonlee228.github.io/browser-standard-test-page/> 입니다.
   모든 내부 링크가 상대 경로이므로 프로젝트 사이트 하위 경로에서 그대로 동작합니다.

`.nojekyll` 파일은 GitHub Pages 의 Jekyll 처리를 끄는 용도입니다. 점으로 시작하는
파일(`.hidden-보고서.xlsx` 등)을 올릴 때 빠지지 않도록 주의하세요.

## 구성

| 경로 | 설명 |
| --- | --- |
| `index.html` | 테스트 페이지 본문 |
| `contents/popup-target.html` | 새 창·iframe·리다이렉트 대상 페이지 |
| `contents/redirect.html` | 클라이언트 리다이렉트(meta refresh, location.replace, location.href) |
| `contents/print.html` | 인쇄 전용 테스트 페이지 |
| `contents/form-echo.html` | 폼(GET) 제출 값 표시 |
| `contents/image`, `contents/audio`, `contents/video`, `contents/pdf` | 직접 만든 샘플 미디어 |
| `downloads/` | 다운로드 샘플 파일, `manifest.json`, 정적 파일 목록(`index.html`) |
| `tools/local-agent.ps1` | 보안 플러그인 연동 테스트용 가짜 로컬 에이전트(PowerShell) |
| `LICENSE` | MIT License |

## 정적 호스팅(GitHub Pages)에서 지원하지 않는 항목

아래 항목은 서버가 응답 헤더나 상태 코드를 제어해야 하므로 GitHub Pages 에서는
동작하지 않습니다. 깨진 링크(404)가 남지 않도록 링크를 없애고
"정적 호스팅(GitHub Pages) 미지원 — 서버 환경 필요" 로 표시했습니다.

- HTTP 301 / 302 서버 리다이렉트
- `Content-Disposition: attachment` 강제 다운로드, `inline`, 헤더 파일명(`filename*`) 경로
- HTTP Basic 인증
- POST 응답 다운로드
- 전송 속도 제한(64KB/s) 경로 — 버튼은 `downloads/sample.bin` 을 받습니다
- 1GB 초대용량 파일 — 저장소에 포함하지 않았고 버튼·링크를 비활성화했습니다

클라이언트 쪽에서 처리하는 항목은 그대로 동작합니다: `location.href`,
`<meta http-equiv="refresh">`, `location.replace`, History API, `<a download>`,
Blob / data: URL 다운로드, 클라이언트 SHA-256 업로드 확인 등.

## 샘플 파일 안내

- 이미지·오디오·영상·PDF 는 원본 페이지의 파일을 대신해 직접 만든 샘플입니다.
  영상은 원본(4K, 약 63MB)보다 작은 샘플(720p, 약 0.2MB)입니다.
- `downloads/` 의 `.exe`, `.msi`, `.hwp` 는 실제 실행 파일이나 문서가 아닌 텍스트
  더미입니다. 확장자 기준 허용/차단 확인에만 쓸 수 있습니다.
- 확장자 우회(실행 파일 위장) 테스트용 PE 실행 파일은 저장소·브라우저 안전을 위해
  공개 정적 빌드에서 제외했습니다.

## 라이선스

MIT License. [LICENSE](LICENSE) 참고.
