import SwiftUI
import SafariServices

struct SFSafariVC: UIViewControllerRepresentable {
    var url: URL
    typealias UIViewControllerType = SFSafariViewController
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.barCollapsingEnabled = false
        let safariViewController = SFSafariViewController(url: url, configuration: config)
        return safariViewController
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {
    }
}

struct SFSafariView: View {
    var url: URL
    var body: some View {
        SFSafariVC(url: url)
            .toolbar(.hidden, for: .navigationBar)
            .ignoresSafeArea(.all)
    }
}
