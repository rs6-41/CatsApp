//
//  WhatsNewView.swift
//  CatsApp
//
//  Created by 颯毅 on 2026/01/06.
//

import SwiftUI

struct WhatsNewItem: View {
    @State var systemName:String
    @State var iconColor:Color
    @State var title:String
    @State var description:String
    var body: some View {
        HStack(spacing:5) {
            ZStack {
                Color.black
                    .opacity(0.001)
                    .frame(width:50,height:1)
                Image(systemName: systemName)
                    .font(.system(size:30))
                    .foregroundStyle(iconColor)
            }
            HStack {
                VStack(alignment:.leading) {
                    Text(title)
                        .bold()
                    Text(description)
                }
                Spacer()
            }
            .frame(width:300)
        }.padding(.vertical,5)
    }
}
