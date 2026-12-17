import SwiftUI

struct ServerURL: Codable {
    let localhost: String
    let dev: String
    let beta: String
    let rel: String
}

let serverURL = ServerURL(
        localhost:"http://localhost:8080/API",
        dev:"https://dev.cat.rs6apps.com/API",
        beta:"https://beta.cat.rs6apps.com/API",
        rel:"https://cat.rs6apps.com/API"
    )


let termsURL = URL(string: "https://cat.rs6apps.com/terms/")!
let privacyURL = URL(string: "https://cat.rs6apps.com/privacy/")!
