import SwiftUI

struct MailFormView: View {
    @Binding var email:String
    @Binding var password:String
    var body: some View {
        VStack {
            TextField(String(localized:"loginbox.mail"), text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .textInputAutocapitalization(.never)
            SecureField(
                String(localized:"loginbox.password"),
                text: $password
            )
            .textContentType(.password)
            .textFieldStyle(RoundedBorderTextFieldStyle())
        }.accessibilityElement(children: .contain)
        
    }
}

#Preview {
    MailFormView(email:.constant(""),password:.constant(""))
}
