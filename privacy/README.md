# Privacy Fork Maintenance Notes

## Upstream baseline compatibility corrections

The privacy fork retains two narrow Android corrections that are unrelated to
monetization removal but are required to make the upstream baseline verifiable.
They must be included in the generated Android patch and reapplied by
`privacy-sync.yml` before the Android build, test, lint, and privacy gates run.

### Espresso test dependency

- Upstream declaration: `android/gradle/libs.versions.toml` sets
  `espressoCore = "3.5.2"`.
- Correction: set it to `"3.5.1"`.
- Reason: `androidx.test.espresso:espresso-core:3.5.2` is not published in
  Google's Maven repository; `3.5.1` is published.
- Scope: `androidTestImplementation` only. It is a device-test dependency and
  is not packaged into release builds or used at application runtime.

### Code-block parser unit test fixture

- Upstream file: `android/app/src/test/java/com/example/llmhub/utils/CodeBlockParserTest.kt`.
- Correction: use actual line breaks in the `parses fenced block with language`
  test's triple-quoted Markdown input, rather than literal `\\n` characters.
- Reason: triple-quoted Kotlin strings do not interpret `\\n`; the original
  fixture was one physical line while asserting multi-line fenced-Markdown
  parsing. `CodeBlockParser` needs no production-code change.
- Scope: JVM test fixture only; no packaged application behavior changes.

### Inline-code content extraction

- Upstream file: `android/app/src/main/java/com/llmhub/llmhub/utils/CodeBlockParser.kt`.
- Correction: use Flexmark `Code.text` rather than `Code.chars` when creating an
  inline `CodeBlock`.
- Reason: `chars` contains the original Markdown delimiters (for example,
  `` `inline` ``), while `text` contains the code content (`inline`). This
  matches `CodeBlockParser`'s documented extraction contract and its JVM test.
- Scope: Markdown parsing behavior only; no networking, monetization, or model
  behavior changes.

## Regeneration requirement

When rebasing this fork to a new upstream commit, apply these corrections as
part of `privacy/patches/0001-android-remove-monetization.patch` (or its direct
successor if the patch series is renumbered). Do not silently drop them during
patch refresh. The Android baseline gate must run after application and before
publication:

```bash
cd android
./gradlew --no-daemon :app:assembleDebug :app:testDebugUnitTest :app:lintDebug
```

The gate is successful only when the debug APK is produced, unit-test reports
contain no failures, and lint completes successfully.

## Android lint baseline

`android/lint-baseline.xml` records the upstream lint backlog present before
privacy implementation. It allows lint to fail on findings introduced after the
baseline, while preserving the current 72 error-level findings for a separate
quality-and-safety remediation effort. The baseline neither fixes nor disables
the underlying checks, and it has no effect on packaged app behavior.

Retain both `android/lint-baseline.xml` and the `baseline =
file("lint-baseline.xml")` setting in `android/app/build.gradle.kts` in the
generated Android patch. Do not refresh the baseline as part of an upstream
sync unless the changed entries have been reviewed and documented.
