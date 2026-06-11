//
//  RootTabView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 앱 루트: 상품 관리 / 태그 연결 탭
struct RootTabView: View {
    var body: some View {
        TabView {
            ProductListView()
                .tabItem {
                    Label("상품", systemImage: "list.bullet.rectangle.fill")
                }

            ScanView()
                .tabItem {
                    Label("태그", systemImage: "antenna.radiowaves.left.and.right")
                }
        }
    }
}

#Preview {
    RootTabView()
}
