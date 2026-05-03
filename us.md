# RigKit - iOS Development Guide

## Executive Summary

RigKit is a mobile-first field service management app designed for independent contractors and solo tradespeople in the US market. The app's core promise is enabling a professional quote in 30 seconds from a job site, with seamless conversion to invoice and payment tracking.

**Product Vision**: "The 30-Second Quote App for Solo Contractors"

**Target Audience**: Independent contractors, handymen, plumbers, electricians, HVAC technicians, and landscapers with 1-3 person operations earning $3K-15K/month.

**Key Differentiators**:
- 3-step quote creation vs 5-8 steps in competitors
- $9.99/month Pro tier vs $39-599/month for competitors
- Full offline capability with CloudKit sync
- Zero third-party dependencies (Apple native only)
- No per-user pricing ever

## Competitive Analysis

| App | Strengths | Weaknesses | Our Advantage |
|-----|-----------|------------|---------------|
| Jobber | Clean workflows, QBO integration, strong Canadian support | $49-249/mo, per-user fees, basic reporting, QBO sync glitches | 74% cheaper, no per-user fees, offline-first |
| Housecall Pro | Marketing automation, same-day deposits, consumer financing | $49-189/mo, per-user fees, feature bloat, steep learning curve | Simpler, faster, mobile-native, 3-tap rule |
| ServiceTitan | Comprehensive ERP, advanced reporting, dispatch | $398+/mo + $5K-50K implementation, 3+ month setup, enterprise-only | Zero setup, instant onboarding, solo-focused |
| AllBetter | Low price ($29/mo), simple | New product, limited features | More features in free tier, better PDF |
| TradePilot | AI features, $29/mo | Limited AI, narrow focus | Broader feature set, offline, CloudKit sync |

## Apple Design Guidelines Compliance

- **Clarity**: SF Pro typography, high-contrast colors readable in outdoor sunlight, minimal chrome
- **Deference**: Content-first layout, translucent headers, card-based UI with system backgrounds
- **Depth**: Layered navigation with sheet presentations, visual hierarchy through elevation
- **Consistency**: Standard TabView navigation, system controls, SF Symbols throughout
- **Direct Manipulation**: Drag-to-reorder line items, swipe actions on lists, pull-to-refresh
- **Feedback**: Haptic feedback on key actions, real-time calculation updates, status badges
- **Accessibility**: VoiceOver labels, Dynamic Type support, 4.5:1 contrast ratio minimum, 44pt minimum touch targets
- **Dark Mode**: Full support with semantic colors, automatic adaptation
- **iPad**: Adaptive layout with max-width 720pt for content, no restrictive tab styles

## Technical Architecture

- **Language**: Swift 5.9+
- **Framework**: SwiftUI (primary), UIKit (PDF generation via UIGraphicsPDFRenderer)
- **Data**: SwiftData with @Model macro, CloudKit Private DB for sync
- **PDF**: PDFKit (UIGraphicsPDFRenderer), no third-party dependencies
- **Payments**: StoreKit 2 for IAP subscriptions
- **Offline**: SwiftData local-first, CloudKit sync on network restore
- **Architecture**: MVVM with @Observable
- **Minimum iOS**: 17.0

## Module Structure

```
RigKit/
├── RigKitApp.swift
├── Models/
│   ├── Client.swift
│   ├── Job.swift
│   ├── Estimate.swift
│   ├── Invoice.swift
│   ├── LineItem.swift
│   ├── ServiceCatalogItem.swift
│   ├── JobPhoto.swift
│   └── BusinessInfo.swift
├── ViewModels/
│   ├── QuoteViewModel.swift
│   ├── InvoiceViewModel.swift
│   ├── ClientViewModel.swift
│   ├── DashboardViewModel.swift
│   └── SubscriptionManager.swift
├── Views/
│   ├── Main/
│   │   ├── MainTabView.swift
│   │   └── DashboardView.swift
│   ├── Quote/
│   │   ├── QuickQuoteView.swift
│   │   ├── LineItemEditor.swift
│   │   └── QuotePreviewView.swift
│   ├── Invoice/
│   │   ├── InvoiceListView.swift
│   │   └── InvoiceDetailView.swift
│   ├── Client/
│   │   ├── ClientListView.swift
│   │   └── ClientDetailView.swift
│   ├── Settings/
│   │   ├── SettingsView.swift
│   │   ├── BusinessInfoView.swift
│   │   ├── ServiceCatalogView.swift
│   │   └── ContactSupportView.swift
│   ├── Onboarding/
│   │   └── OnboardingView.swift
│   └── Components/
│       ├── AmountInput.swift
│       ├── SignaturePad.swift
│       ├── StatusBadge.swift
│       └── PaywallView.swift
├── Services/
│   ├── PDFGenerator.swift
│   ├── OfflineSyncManager.swift
│   └── NotificationManager.swift
└── Persistence/
    └── DataController.swift
```

## Implementation Flow

1. Create Xcode project with SwiftUI, SwiftData, iOS 17.0 minimum
2. Define SwiftData models: Client, Job, Estimate, Invoice, LineItem, ServiceCatalogItem, JobPhoto, BusinessInfo
3. Build MainTabView with 4 tabs: Dashboard, Jobs, Clients, Settings
4. Implement DashboardView with revenue card, quick stats, recent activity, CTA button
5. Build QuickQuoteView: 3-step flow (Client > Items > Preview & Send)
6. Implement LineItemEditor with manual entry and ServiceCatalog integration
7. Build QuotePreviewView with real-time total calculation
8. Implement InvoicePDFGenerator using UIGraphicsPDFRenderer
9. Build InvoiceListView with status filtering (All/Draft/Sent/Paid/Overdue)
10. Build InvoiceDetailView with one-tap estimate-to-invoice conversion
11. Implement ClientListView with search and ClientDetailView
12. Build ServiceCatalogView with pre-populated industry templates
13. Implement BusinessInfoView for onboarding business details
14. Build SettingsView with iCloud toggle, subscription management, policy links
15. Implement SubscriptionManager with StoreKit 2
16. Build PaywallView with Apple IAP guidelines compliance
17. Implement OnboardingView for first-launch setup
18. Add ContactSupportView with feedback backend integration
19. Add NotificationManager for overdue reminders
20. Test on iPhone and iPad simulators, verify offline mode

## UI/UX Design Specifications

- **Color Scheme**:
  - Primary Blue: #007AFF (trust, professional, system blue)
  - Success Green: #34C759 (paid, approved)
  - Warning Orange: #FF9500 (overdue, pending)
  - Error Red: #FF3B30 (overdue invoices, declined)
  - Background Light: #F2F2F7 / Dark: #1C1C1E
  - Card Light: #FFFFFF / Dark: #2C2C2E
  - Text Primary: #000000 / #FFFFFF
  - Text Secondary: #8E8E93

- **Typography**:
  - Page Title: SF Pro 28pt Bold
  - Card Title: SF Pro 17pt Semibold
  - Body: SF Pro 15pt Regular
  - Caption: SF Pro 13pt Regular
  - Amounts: SF Pro Mono 22pt Bold
  - Status Labels: SF Pro 12pt Medium

- **Layout**:
  - 16pt standard spacing
  - 12pt card corner radius
  - 50pt minimum button height (glove-friendly)
  - 44x44pt minimum touch targets
  - iPad content max-width: 720pt centered
  - Bottom TabView with 4 tabs: Dashboard, Jobs, Clients, Settings

- **Animations**:
  - Standard SwiftUI transitions (.slide, .opacity)
  - Haptic feedback on key actions
  - Respect UIAccessibility.isReduceMotionEnabled

## Code Generation Rules

- Architecture: MVVM + SwiftData
- Data flow: View -> ViewModel -> Model -> SwiftData -> CloudKit
- Offline: SwiftData local-first, CloudKit sync on restore
- Error handling: try? + async/await + Result
- Naming: PascalCase (types), camelCase (properties/methods)
- Minimum target: iOS 17.0
- No third-party dependencies
- No comments in code
- No force unwraps (use if let / guard let / optional chaining)
- No global state (use @Environment / @Observable / SwiftData)
- All SwiftData attributes must be optional or have default values
- All relationships must have inverse relationships
- iPad: .frame(maxWidth: 720).frame(maxWidth: .infinity) for ScrollView content
- Never use .tabViewStyle(.sidebarAdaptable)

## Build & Deployment Checklist

1. Verify Bundle ID: com.zzoutuo.RigKit
2. Verify Deployment Target: iOS 17.0
3. Verify Swift Language Version: 5.0
4. App Icon generated and configured in Asset Catalog
5. Capabilities configured (CloudKit, Push Notifications)
6. StoreKit Configuration file created for IAP testing
7. Build succeeds on iPhone simulator
8. Build succeeds on iPad simulator
9. App launches and core features work on both simulators
10. Policy pages deployed to GitHub Pages
11. App Store metadata prepared (keytext.md)
12. Screenshots captured for iPhone and iPad
