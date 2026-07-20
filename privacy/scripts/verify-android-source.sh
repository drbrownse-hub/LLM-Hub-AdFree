#!/usr/bin/env bash
set -euo pipefail

readonly ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly APP="$ROOT/android/app"
readonly DENY_PATTERN='AdManager|ConsentManager|BillingManager|PremiumScreen|BannerAd|InterstitialAd|RewardedAd|isPremium|onNavigateToPremium|DEBUG_PREMIUM|ADMOB_|play-services-ads|user-messaging-platform|billing-ktx|AD_ID'

if rg -n -i "$DENY_PATTERN" "$APP/src/main" "$APP/build.gradle.kts" --glob '!lint-baseline.xml'; then
    echo "Android privacy source verification failed: prohibited monetization token found." >&2
    exit 1
fi

echo "Android privacy source verification passed: $APP"
