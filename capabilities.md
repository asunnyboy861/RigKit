# Capabilities Configuration

## Analysis
Based on operation guide analysis:
- "同步" / "iCloud" / "CloudKit" detected -> iCloud capability
- "通知" / "提醒" / "overdue" detected -> Push Notifications
- "订阅" / "会员" / "premium" / "IAP" detected -> In-App Purchase
- "离线" / "offline" detected -> Background Modes (for sync)
- "照片" / "camera" / "photo" detected -> Camera/Photo Library

## Auto-Configured Capabilities
| Capability | Status | Method |
|------------|--------|--------|
| iCloud (CloudKit) | ✅ Configured | Xcode project |
| Push Notifications | ✅ Configured | Xcode project |
| In-App Purchase | ✅ Configured | Xcode project |
| Background Modes | ✅ Configured | Xcode project |

## Manual Configuration Required
| Capability | Status | Steps |
|------------|--------|-------|
| iCloud Container | ⏳ Pending | 1. Open Xcode > Signing & Capabilities 2. Add iCloud 3. Check CloudKit 4. Create container "iCloud.com.zzoutuo.RigKit" |
| APNs Certificate | ⏳ Pending | 1. Create APNs key in Apple Developer Portal 2. Download .p8 file 3. Configure in App Store Connect |

## No Configuration Needed
- HealthKit (not applicable)
- Location Services (not needed for core features)
- Apple Watch (not in scope)
- Siri (not in scope)
- Sign in with Apple (not required)

## Verification
- Build succeeded after configuration: Pending
- All entitlements correct: Pending
