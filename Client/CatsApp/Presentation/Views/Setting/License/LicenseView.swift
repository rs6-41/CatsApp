//
//  LicenseView.swift
//  CatsApp
//
//  Created by 颯毅 on 2026/01/29.
//

import SwiftUI
import LicenseList

struct LicenseView: View {
    var body: some View {
        List {
            NavigationLink(destination: {
                MaterialLicenseView()
            }, label: {
                Text(LocalizedStringKey("license.material.link"))
            })
            NavigationLink(destination: {
                LicenseListView()
                    .licenseViewStyle(.withRepositoryAnchorLink)
                    .navigationTitle("LICENSE")
            }, label: {
                Text(LocalizedStringKey("license.library.link"))
            })
        }
        .navigationTitle("setting.license")
    }
}

#Preview {
    LicenseView()
}
