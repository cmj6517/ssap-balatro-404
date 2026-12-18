# SSAP & SSAP 404 포커 · 여의도 Ivy 골프존

발라트로(Balatro) 스타일의 포커 덱빌딩 미니 게임입니다. 여의도 **Ivy 골프존**에서 차례를 기다리며 한 손으로 빠르게 즐길 수 있도록 만들었습니다.
골프 테마(파3 티오프 → 파4 어프로치 → 보스 블라인드)와 **SSAP & SSAP 2030 GOLF** 로고·네온 라임 포인트를 녹였습니다.

- 라이브(웹 · 회원가입/랭킹 포함): Vercel 배포 주소
- 오프라인 미니앱: `mini-apps/balatro-404/index.html` (같은 게임 코어, `ONLINE=false` — 회원가입·온라인 랭킹 없이 로컬 최고기록만 저장)
- 저장소: `https://github.com/cmj6517/ssap-balatro-404`

## 구성

| 파일 | 내용 |
| --- | --- |
| `index.html` | 게임 전체(단일 HTML). `const ONLINE = true` 로 웹 전용 계정·랭킹 모듈 활성화 |
| `ssap-logo.png` | 첨부 로고 이미지에서 검은 여백·폰 상태바를 잘라낸 로고(헤더 배지·덱 뒷면·상점·랭킹에 사용) |
| `api/config.js` | Vercel 서버리스 함수 `GET /api/config` — Supabase 공개 연결 정보(URL·anon key)만 내려줌 |
| `supabase/schema.sql` | `scores` 테이블 + RLS 정책(본인 행만 쓰기, 전체 읽기) |
| `vercel.json` | 정적 배포 + 보안 헤더 |

빌드 도구 없음. 정적 파일이며 `api/config.js`만 Vercel Node 서버리스 함수로 동작합니다.

## 게임 규칙 요약

- 52장 표준 덱, 손패 8장, 핸드 4회·버리기 3회·시작 자금 $4.
- 앤티 1~8+(9 이후 무한 스케일): `파3 티오프`(스몰) → `파4 어프로치`(빅) → `보스 블라인드` 순서.
- 보스 6종(앤티마다 무작위 순서): OB 해저드(♠ 봉쇄), 워터 해저드(♥ 봉쇄), 벙커 트랩(♦ 봉쇄), 러프 함정(♣ 봉쇄), 3퍼트 저주(핸드 -1), 캐디 부재(버리기 0).
- 족보 9종: 하이 카드 · 원 페어 · 투 페어 · 쓰리 오브 어 카인드 · 스트레이트 · 플러시 · 풀 하우스 · 포 오브 어 카인드 · 스트레이트 플러시 (족보별 레벨업은 행성 카드로).
- 조커 16종(최대 5슬롯): 기본 조커, 하트 애호가, 다이아 백작, 스페이드 기사, 클로버 신사, 페이스 마스터, 에이스 헌터, **멀리건 찬스**, **버디 찬스**, **홀인원 배수**, **캐디의 조언**, 하이롤러, 라스트 스탠드, 티끌 모아, 이븐파 페이스, 보기 플레이.
- 상점: 조커·행성·타로 카드 4개 진열, 리롤 $5, 남은 핸드 보너스 $1/핸드 + 상금. 타로 3종(힘/연인/유리)으로 덱 카드 강화(보너스 +30 칩, 멀티 +4 배수, 유리 ×2 배수·1/4 파괴).
- 한 손 플레이: 최소 44px 터치 타깃, `⏩` 속도(×1/×2/×4), 점수 연출 중 **건너뛰기**(또는 테이블 탭) 지원.
- 효과음: `window.AudioContext || window.webkitAudioContext` 가 있을 때만 Web Audio로 재생(음소거 토글). 외부 요청 0건.
- 저장: `balatro404_run`(현재 런), `balatro404_best`(최고 기록), `balatro404_mute`, `balatro404_speed`, `balatro404_nick` — 모두 사용자 액션 시점에만 저장.
- 모바일 세로(<800px): 상단 컴팩트 패널 + 조커 바 + 손패 + 하단 버튼. 800px 이상(`<html data-wide>`): 좌측 사이드바 + 우측 테이블.

## 웹 버전: 회원가입 · 구글 로그인 · 쌉앤쌉 랭킹

랭킹 모달(`🏆 쌉앤쌉 랭킹`)에서 **이메일 회원가입 / 이메일 로그인 / Google 로그인**, **쌉앤쌉 닉네임 설정**, **실시간 순위(15초 자동 새로고침)** 를 제공합니다.
백엔드는 **Supabase**(Auth + Postgres REST)를 사용하며, 브라우저가 Supabase REST API를 직접 호출합니다(anon key는 공개용 키, 쓰기는 RLS로 본인 행만 허용).

> ⚠️ 현재 이 저장소는 `SUPABASE_URL`·`SUPABASE_ANON_KEY` 환경변수가 없으면 **랭킹 서버 미연결 상태**로 배포되며, 이때 사이트는 가짜 순위를 보여주지 않고 "랭킹 서버가 아직 연결되지 않았습니다" 안내와 함께 로컬 최고기록만 저장합니다.

### 연결에 필요한 최소 설정 (약 10분)

1. **Supabase 프로젝트 생성** (무료 플랜) → Project Settings → API 에서 `Project URL` 과 `anon public` key 확인.
2. **SQL 실행**: Supabase → SQL Editor → `supabase/schema.sql` 내용 전체 붙여넣고 Run. (`scores` 테이블 + RLS 정책 생성)
3. **Vercel 환경변수**: Vercel 프로젝트(`cmj6517/ssap-balatro-404`) → Settings → Environment Variables (Production, Preview, Development 모두)
   - `SUPABASE_URL` = `https://<project-ref>.supabase.co`
   - `SUPABASE_ANON_KEY` = anon public key
   - (선택) `GOOGLE_LOGIN=off` — 구글 로그인 버튼을 잠시 숨길 때
   - 그 후 **Redeploy** 하면 `/api/config` 가 `configured: true` 를 반환하며 회원가입·랭킹이 바로 동작합니다.
4. **이메일 회원가입 설정**: Supabase → Authentication → Providers → Email 활성화 상태 확인. "Confirm email" 을 켜면 가입 확인 메일을 누른 뒤 로그인하는 흐름이 되고, 끄면 가입 즉시 로그인됩니다.
5. **Google 로그인 설정**:
   - Google Cloud Console → APIs & Services → OAuth consent screen 설정 → Credentials → OAuth client ID(Web application) 생성.
   - Authorized redirect URI 에 `https://<project-ref>.supabase.co/auth/v1/callback` 입력.
   - Supabase → Authentication → Providers → Google → Client ID / Secret 입력 후 Enable.
   - Supabase → Authentication → URL Configuration → **Site URL** 과 **Redirect URLs** 에 배포 주소(`https://ssap-balatro-404.vercel.app` 및 커스텀 도메인)를 추가. (Google 로그인 후 배포 주소로 돌아오기 위함)
6. **Vercel Redeploy** 후 `🏆 쌉앤쌉 랭킹` 모달에서 회원가입/로그인 → 닉네임 설정 → 블라인드 클리어 시 내 최고 기록이 `scores` 테이블에 자동 upsert 됩니다.

### 랭킹 동작 방식

- 클라이언트: `GET /api/config` → Supabase URL/anon key 수신 → GoTrue REST(`/auth/v1/signup`, `/auth/v1/token`, `/auth/v1/user`, `/auth/v1/authorize?provider=google`)로 인증.
- 기록: 블라인드 클리어·게임 오버 시 `balatro404_best` 가 갱신되면, 로그인 상태일 때 `POST /rest/v1/scores?on_conflict=user_id` 로 최고 점수/앤티/핸드를 upsert (기존 행과 최댓값 병합).
- 순위: `GET /rest/v1/scores?order=best_score.desc,best_ante.desc&limit=20` — 모달이 열려 있는 동안 15초마다 자동 새로고침.
- 닉네임: 회원가입 시 입력(기본값 `쌉앤쌉`) → `user_metadata.nickname` 에 저장하고 `scores.nickname` 에 함께 기록. 랭킹 모달에서 변경 가능.
