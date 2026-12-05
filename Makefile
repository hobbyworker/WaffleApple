# Waffle — xcodebuild · swift 한 줄을 외우지 않기 위한 메뉴. 로직은 없다.

PROJECT := Waffle.xcodeproj
SCHEME  := Waffle
DEST    := platform=macOS
KIT     := Packages/WaffleKit
# 명령줄 빌드는 Xcode 와 다른 DerivedData 를 쓴다 — 같은 것을 함께 쓰면 빌드 기록이 깨진다.
DERIVED := build/DerivedData
XCB     := xcodebuild -project $(PROJECT) -derivedDataPath $(DERIVED)

.PHONY: help test app-test build check
.DEFAULT_GOAL := help

help:  ## 사용 가능한 명령 보기
	@awk 'BEGIN{FS=":.*## "} /^[a-z][a-z-]*:.*## /{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}' $(MAKEFILE_LIST)

# Domain · DataLayer · Presentation — 앱을 띄우지 않는다.
test:  ## 층의 테스트 (앱을 띄우지 않는다)
	swift test --package-path $(KIT)

# 앱 번들 · 창 · 화면이 있어야 하는 것 (WaffleTests). 앱이 테스트의 호스트로 잠깐 뜬다.
# UI 테스트는 스킴에서 뺐다 — 근거는 WaffleUITests.swift 머리말.
app-test:  ## 앱을 호스트로 하는 테스트 (앱이 잠깐 뜬다 — 번들 · 창 · 화면)
	$(XCB) -scheme $(SCHEME) -destination '$(DEST)' test

build:  ## 빌드. warnings-as-errors 라 경고 하나가 곧 실패다
	$(XCB) -scheme $(SCHEME) -destination '$(DEST)' build

# 컴파일러가 막지 못하는 것 — 층의 경계, 프로젝트 파일의 DEVELOPMENT_TEAM, 서명 설정, 카탈로그 동기화 ·
# 번역 · 오른쪽에서 왼쪽. 자세한 것은 scripts/check.py 머리말. 카탈로그는 빌드한 결과로 보므로 build 뒤에.
check:  ## 컴파일러가 못 지키는 것을 본다 (build 뒤에) — 커밋 전에
	@python3 scripts/check.py
