import PhotosUI
import SwiftUI

private let signupFee = 25

struct ProviderRegisterView: View {
    @Environment(ProviderStore.self) private var providerStore
    @Environment(\.dismiss) private var dismiss
    @State private var step = 1
    @State private var form = ProviderApplication()
    @State private var showSuccess = false
    @State private var showSendError = false
    @State private var submitting = false

    @State private var photoItem: PhotosPickerItem?
    @State private var idItem: PhotosPickerItem?
    @State private var licenseItem: PhotosPickerItem?

    private var canContinue: Bool {
        switch step {
        case 1:
            return !form.businessName.trimmingCharacters(in: .whitespaces).isEmpty && !form.category.isEmpty
                && !form.area.isEmpty && !form.phone.trimmingCharacters(in: .whitespaces).isEmpty && form.email.contains("@")
        case 2:
            return form.photoAttached && form.idAttached && form.licenseAttached
        case 3:
            return !form.cardName.trimmingCharacters(in: .whitespaces).isEmpty
                && form.cardNumber.filter(\.isNumber).count >= 15
                && form.expiry.count == 5 && form.cvc.count >= 3
        default:
            return true
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ProgressView(value: Double(step), total: 4)
                .tint(.white)
                .background(Theme.cyan)
                .animation(.snappy, value: step)

            ScrollView {
                VStack(spacing: 24) {
                    Group {
                        switch step {
                        case 1: businessStep
                        case 2: documentsStep
                        case 3: paymentStep
                        default: feeStep
                        }
                    }
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .opacity))

                    Button {
                        if step < 4 {
                            withAnimation(.snappy) { step += 1 }
                        } else {
                            let submittedForm = form
                            submitting = true
                            Task {
                                let sent = await ApplicationUploader.send(
                                    form: submittedForm, photo: photoItem, id: idItem, license: licenseItem)
                                submitting = false
                                if sent {
                                    providerStore.submit(submittedForm)
                                    showSuccess = true
                                } else {
                                    showSendError = true
                                }
                            }
                        }
                    } label: {
                        if submitting {
                            HStack(spacing: 10) {
                                ProgressView().tint(.white)
                                Text("Sending your application…")
                            }
                        } else {
                        Text(step < 4 ? LocalizedStringKey("Continue") : LocalizedStringKey("Pay $\(signupFee) & Submit"))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(canContinue && !submitting ? Theme.cyan : Theme.cyan.opacity(0.4),
                                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    .buttonStyle(PressableStyle())
                    .disabled(!canContinue || submitting)
                    .sensoryFeedback(.success, trigger: showSuccess)
                }
                .padding(16)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background)
        .navigationTitle("Become a Provider")
        .navigationBarTitleDisplayMode(.inline)
        .coloredNavBar(Theme.cyan)
        .navigationBarBackButtonHidden(step > 1)
        .toolbar {
            if step > 1 {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.snappy) { step -= 1 }
                    } label: {
                        Image(systemName: "chevron.left").fontWeight(.semibold)
                    }
                    .accessibilityLabel("Back")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Text("Step \(step) of 4").font(.system(size: 13)).foregroundStyle(.white.opacity(0.85))
            }
        }
        .onChange(of: photoItem) { _, item in if item != nil { form.photoAttached = true } }
        .onChange(of: idItem) { _, item in if item != nil { form.idAttached = true } }
        .onChange(of: licenseItem) { _, item in if item != nil { form.licenseAttached = true } }
        .alert("Couldn't send your application. Please check your connection and try again.", isPresented: $showSendError) {
            Button("Done") { }
        }
        .alert("Application Submitted", isPresented: $showSuccess) {
            Button("Done") { dismiss() }
        } message: {
            Text("Thanks for applying! Your application and $\(signupFee) signup fee have been received. We'll review your verification documents and notify you once approved.")
        }
    }

    // MARK: Steps

    private var businessStep: some View {
        StepCard(title: "Business Information") {
            Text("Annual $\(signupFee) USD signup fee required at the end of this application.")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(hex: "#92400E"))
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(hex: "#FEF3C7"), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            FormField(label: "Business name", text: $form.businessName)

            Text("Service category").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
            FlowLayout(spacing: 8) {
                ForEach(MockData.categories) { c in
                    ChipButton(label: c.name, selected: form.category == c.id, color: c.accent) { form.category = c.id }
                }
            }
            Text("Primary area").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
            FlowLayout(spacing: 8) {
                ForEach(MockData.areas) { a in
                    ChipButton(label: a.name, selected: form.area == a.id) { form.area = a.id }
                }
            }
            FormField(label: "Phone number", text: $form.phone, keyboard: .phonePad, content: .telephoneNumber)
            FormField(label: "Email address", text: $form.email, keyboard: .emailAddress, content: .emailAddress)
            FormField(label: "Describe your services", text: $form.description, multiline: true)
        }
    }

    private var documentsStep: some View {
        StepCard(title: "Verify Your Identity") {
            Text("Upload clear photos of each document. Applications are reviewed within 2 business days.")
                .font(.system(size: 13)).foregroundStyle(Theme.textMuted)
            DocumentSlot(icon: "person.crop.square", label: "Profile photo", attached: form.photoAttached, item: $photoItem)
            Text("ID type").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textDark)
            HStack(spacing: 8) {
                ChipButton(label: "ID Card", selected: form.idType == .idCard) { form.idType = .idCard }
                ChipButton(label: "Passport", selected: form.idType == .passport) { form.idType = .passport }
            }
            DocumentSlot(icon: "person.text.rectangle", label: form.idType == .idCard ? "ID card" : "Passport",
                         attached: form.idAttached, item: $idItem)
            DocumentSlot(icon: "briefcase", label: "Business license / work permit",
                         attached: form.licenseAttached, item: $licenseItem)
        }
    }

    private var paymentStep: some View {
        StepCard(title: "Payment Method") {
            Text("Your card will be charged the $\(signupFee) signup fee when you submit your application.")
                .font(.system(size: 13)).foregroundStyle(Theme.textMuted)
            FormField(label: "Cardholder name", text: $form.cardName, content: .creditCardName)
            FormField(label: "Card number", text: $form.cardNumber, keyboard: .numberPad, content: .creditCardNumber)
            HStack(spacing: 12) {
                FormField(label: "MM/YY", text: Binding(
                    get: { form.expiry },
                    set: { form.expiry = Self.formatExpiry($0) }
                ), keyboard: .numberPad)
                FormField(label: "CVC", text: Binding(
                    get: { form.cvc },
                    set: { form.cvc = String($0.filter(\.isNumber).prefix(4)) }
                ), keyboard: .numberPad)
            }
        }
    }

    private var feeStep: some View {
        VStack(spacing: 8) {
            Text("$\(signupFee)")
                .font(.system(size: 48, weight: .heavy))
                .foregroundStyle(Theme.cyan)
            Text("Annual Provider Signup Fee")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.textDark)
            Text("This fee keeps the marketplace trusted and verified. It covers identity checks, document review, and your listing for one full year. You'll be charged when you tap \"Pay & Submit\" below.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textMuted)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.top, 4)
            if !form.cardNumber.isEmpty {
                Label("Card ending \(String(form.cardNumber.filter(\.isNumber).suffix(4)))", systemImage: "creditcard")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textBody)
                    .padding(.top, 8)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .card()
    }

    private static func formatExpiry(_ raw: String) -> String {
        let digits = String(raw.filter(\.isNumber).prefix(4))
        guard digits.count > 2 else { return digits }
        return "\(digits.prefix(2))/\(digits.dropFirst(2))"
    }
}

private struct StepCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizedStringKey(title)).font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textDark)
                .padding(.bottom, 4)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

private struct FormField: View {
    let label: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var content: UITextContentType? = nil
    var multiline = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(LocalizedStringKey(label)).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.textMuted)
            Group {
                if multiline {
                    TextField(LocalizedStringKey(label), text: $text, axis: .vertical).lineLimit(3...6)
                } else {
                    TextField(LocalizedStringKey(label), text: $text)
                }
            }
            .keyboardType(keyboard)
            .textContentType(content)
            .textInputAutocapitalization(keyboard == .emailAddress ? .never : .sentences)
            .autocorrectionDisabled(keyboard != .default)
            .font(.system(size: 15))
            .foregroundStyle(Theme.textDark)
            .padding(12)
            .background(Theme.background, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
    }
}

private struct DocumentSlot: View {
    let icon: String
    let label: String
    let attached: Bool
    @Binding var item: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $item, matching: .images) {
            HStack(spacing: 12) {
                Image(systemName: attached ? "checkmark.circle.fill" : icon)
                    .font(.system(size: 22))
                    .foregroundStyle(attached ? Theme.green : Theme.cyan)
                    .contentTransition(.symbolEffect(.replace))
                Text(attached ? LocalizedStringKey("\(label) • attached") : LocalizedStringKey(label))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(attached ? Color(hex: "#15803D") : Theme.textDark)
                Spacer()
                if !attached {
                    Image(systemName: "icloud.and.arrow.up").foregroundStyle(Theme.textMuted)
                }
            }
            .padding(14)
            .background(attached ? Color(hex: "#F0FDF4") : Theme.background,
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(attached ? Theme.green : Theme.border, lineWidth: 1))
        }
        .buttonStyle(PressableStyle())
    }
}
