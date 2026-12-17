import SwiftUI
import FirebaseCore
import AuthenticationServices
import FirebaseAuth
import GoogleSignIn
import FirebaseAppCheck
import Combine

struct DeleteUserView: View {
    @ObservedObject var user: SessionViewModel
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @Environment(\.dismiss) var dismiss
    @State var deleteAlert = false
    @State var deleteSuccess = false
    @State var deleteError = false
    @State var deleteErrorMessage:LocalizedStringKey? = nil
    @State var newUser = false
    @State private var relogined = false
    @State var isDismissModal = false
    var body: some View {
        NavigationStack {
            LoginView(user: user, newUser: $newUser,relogin:true, relogined: $relogined)
            .navigationDestination(isPresented: $relogined) {
                DeleteUserConfirmView(user: user,isDismissModal:$isDismissModal)
            }
            .onChange(of:isDismissModal) {
                if isDismissModal {
                    dismiss()
                }
            }
        }
    }
}



struct DeleteUserConfirmView: View {
    @ObservedObject var user: SessionViewModel
    @AppStorage("offlineDebugMode") var offlineDebugMode: Bool = false
    @AppStorage("signinType") var signinType = ""
    @AppStorage("signinStatus") var signinStatus = false
    @State var deleteAlert = false
    @State var deleteSuccess = false
    @State var deleteError = false
    @State var deleteErrorMessage:LocalizedStringKey? = nil
    @Binding var isDismissModal:Bool
    var body: some View {
            VStack {
                Text(LocalizedStringKey("account.delete.title"))
                    .font(.largeTitle)
                    .fontWeight(.black)
                Spacer()
                    .frame(height:30)
                WhatsNewItem(systemName: "exclamationmark.triangle.fill", iconColor:Color.yellow, title: String(localized:"account.delete.norecover.title"), description: String(localized:"account.delete.norecover.description"))
                WhatsNewItem(systemName: "checkmark.seal.fill", iconColor:Color.blue,title: String(localized:"account.delete.verification.title"), description: String(localized:"account.delete.verification.description"))
                Spacer()
                Button(action: {
                    deleteAlert.toggle()
                }) {
                    HStack {
                        Spacer()
                        Text(LocalizedStringKey("account.delete.continue.button"))
                            .bold()
                        Spacer()
                    }.padding(.vertical,5)
                }
                .alert(LocalizedStringKey("account.delete.alert.title"), isPresented: $deleteAlert){
                    Button(LocalizedStringKey("ok"), role: .destructive){
                        Task {
                            deleteSuccess = false
                            deleteError = false

                            let ok = await deleteUser()
                            if ok {
                                deleteSuccess = true
                            } else {
                                deleteError = true
                            }
                        }
                    }
                    Button(LocalizedStringKey("cancel"),role:.cancel){
                    
                    }
                } message: {
                    Text(LocalizedStringKey("account.delete.alert.description"))
                }.glassEffect(true)
                    .buttonStyle(.borderedProminent)
                    .padding()
                Button(action: {
                    isDismissModal = true
                }) {
                    Text(LocalizedStringKey("cancel"))
                }.padding(.vertical,8)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: {
                        isDismissModal = true
                    }) {
                        if #available(iOS 26.0, macOS 26.0, macCatalyst 26.0, *) {
                            Image(systemName:"xmark")
                        } else {
                            Text(LocalizedStringKey("close"))
                        }
                    }
                }
            }
            .navigationBarBackButtonHidden()
            .alert(LocalizedStringKey("account.delete.success.title"), isPresented: $deleteSuccess) {
                Button(LocalizedStringKey("ok"), action: {
                    isDismissModal = true
                })
            } message: {
                Text(LocalizedStringKey("account.delete.success.description"))
            }
            .alert(LocalizedStringKey("account.delete.error.title"), isPresented: $deleteError) {
                Button(LocalizedStringKey("ok"), action: {
                    isDismissModal = true
                })
            } message: {
                Text(deleteErrorMessage ?? "")
            }
    }
    
    @MainActor
    func deleteUser() async -> Bool {
        deleteErrorMessage = nil

        guard let ssohash = user.userIdentifier, !ssohash.isEmpty else {
            deleteErrorMessage = LocalizedStringKey("error.account.delete.server")
            return false
        }

        let serverOK = await user.removeAccount(hash: ssohash)
        guard serverOK else {
            deleteErrorMessage = LocalizedStringKey("error.account.delete.server")
            return false
        }

        do {
            try await user.deleteIdentity()
        } catch {
            deleteErrorMessage = "error.account.delete.firebase"
            return false
        }
        signinType = ""
        signinStatus = false
        offlineDebugMode = false
        return true
    }
}
