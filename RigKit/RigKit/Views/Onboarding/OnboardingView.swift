import SwiftUI
import SwiftData

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.modelContext) private var modelContext
    @State private var step = 0
    @State private var businessName = ""
    @State private var ownerName = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var jobType: Job.JobType = .general

    var body: some View {
        TabView(selection: $step) {
            welcomeStep.tag(0)
            businessStep.tag(1)
            tradeStep.tag(2)
            readyStep.tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }

    private var welcomeStep: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: "wrench.and.screwdriver.fill")
                .font(.system(size: 72))
                .foregroundStyle(.blue)
            VStack(spacing: 8) {
                Text("Welcome to RigKit")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("The 30-second quote app\nfor solo contractors")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button("Get Started") {
                withAnimation { step = 1 }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.bottom, 32)
        }
        .padding()
    }

    private var businessStep: some View {
        VStack(spacing: 24) {
            Text("Your Business")
                .font(.title2)
                .fontWeight(.bold)
            Form {
                TextField("Business Name", text: $businessName)
                TextField("Your Name", text: $ownerName)
                TextField("Phone", text: $phone)
                    .keyboardType(.phonePad)
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
            }
            .frame(height: 260)
            Button("Next") {
                withAnimation { step = 2 }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(businessName.isEmpty)
            .padding(.bottom, 32)
        }
        .padding()
    }

    private var tradeStep: some View {
        VStack(spacing: 24) {
            Text("Your Trade")
                .font(.title2)
                .fontWeight(.bold)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(Job.JobType.allCases, id: \.self) { type in
                    Button {
                        jobType = type
                        withAnimation { step = 3 }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: iconForType(type))
                                .font(.title2)
                            Text(type.rawValue)
                                .font(.subheadline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(jobType == type ? Color.blue.opacity(0.15) : Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .foregroundStyle(jobType == type ? .blue : .primary)
                }
            }
            Spacer()
        }
        .padding()
    }

    private var readyStep: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green)
            VStack(spacing: 8) {
                Text("You're All Set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Start creating professional\nquotes in seconds")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button("Start Using RigKit") {
                saveAndFinish()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.bottom, 32)
        }
        .padding()
    }

    private func iconForType(_ type: Job.JobType) -> String {
        switch type {
        case .plumbing: return "drop.fill"
        case .electrical: return "bolt.fill"
        case .hvac: return "thermometer.medium"
        case .handyman: return "hammer.fill"
        case .landscaping: return "leaf.fill"
        case .painting: return "paintbrush.fill"
        case .general: return "wrench.fill"
        }
    }

    private func saveAndFinish() {
        let info = BusinessInfo()
        info.name = businessName
        info.ownerName = ownerName
        info.phone = phone
        info.email = email
        info.jobType = jobType
        info.isOnboarded = true
        modelContext.insert(info)
        hasCompletedOnboarding = true
    }
}
