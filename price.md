# Pricing Configuration

## Monetization Model: Subscription (IAP)

## Subscription Group
- **Group Name**: RigKit Premium
- **Group ID**: RigKit_Premium

## Subscription Tiers

### 1. Pro Monthly
- **Reference Name**: RigKit Pro Monthly
- **Product ID**: `com.zzoutuo.RigKit.proMonthly`
- **Price**: $9.99 per month
- **Display Name**: RigKit Pro
- **Description**: Unlimited quotes, invoices, clients
- **Localization**: English (US)

### 2. Pro Yearly
- **Reference Name**: RigKit Pro Yearly
- **Product ID**: `com.zzoutuo.RigKit.proYearly`
- **Price**: $79.99 per year (33% savings vs monthly)
- **Display Name**: RigKit Pro Annual
- **Description**: Unlimited quotes, invoices, clients
- **Localization**: English (US)

### 3. Pro+Payment Monthly
- **Reference Name**: RigKit Pro+Payment Monthly
- **Product ID**: `com.zzoutuo.RigKit.propayMonthly`
- **Price**: $19.99 per month
- **Display Name**: RigKit Pro+Payment
- **Description**: Pro features + Stripe payments
- **Localization**: English (US)

### 4. Pro+Payment Yearly
- **Reference Name**: RigKit Pro+Payment Yearly
- **Product ID**: `com.zzoutuo.RigKit.propayYearly`
- **Price**: $149.99 per year (37% savings vs monthly)
- **Display Name**: RigKit Pro+Payment Annual
- **Description**: Pro features + Stripe payments
- **Localization**: English (US)

## Free Tier Limits
| Feature | Free Limit |
|---------|-----------|
| Active Clients | 3 |
| Quotes/Month | 5 |
| Invoices/Month | 3 |
| Service Catalog Items | 10 |
| PDF Templates | Basic (1) |
| iCloud Sync | No |
| Signature | No |
| Photos | No |

## Free Trial
- **Duration**: 7 days
- **Type**: Free trial (auto-converts to paid)

## Policy Pages Required
- Support Page: ✅ (Must include subscription management info)
- Privacy Policy: ✅
- Terms of Use: ✅ (REQUIRED for subscription apps)

## Apple IAP Compliance Checklist
- [ ] Auto-renewal terms included in Terms
- [ ] Cancellation instructions included
- [ ] Pricing clearly stated
- [ ] Free trial terms included
- [ ] Restore purchases functionality implemented
