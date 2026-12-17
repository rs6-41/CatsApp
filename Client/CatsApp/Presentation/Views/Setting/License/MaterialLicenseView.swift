//
//  MaterialLicenseView.swift
//  CatsApp
//
//  Created by 颯毅 on 2026/01/29.
//

import SwiftUI

struct MaterialLicenseView: View {
    var body: some View {
        List {
            Section(header:Text("license.material.image")) {
                Text("license.material.pakutaso")
                Text("license.material.fontawesome")
            }
            Section(header:Text("license.material.sound")) {
                Text("license.material.pocketse")
            }
            Section(header:Text("license.material.logo")) {
                Text("license.material.apple")
                Text("license.material.google")
            }
        }.navigationTitle("license.material")
    }
}

#Preview {
    MaterialLicenseView()
}
