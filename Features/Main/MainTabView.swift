// MainTabView.swift

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            // MARK: Mapa (placeholder — feature session 2)
            NavigationStack {
                ContentUnavailableView(
                    String(localized: "tab.map"),
                    systemImage: "map",
                    description: Text("Em breve")
                )
                .navigationTitle(String(localized: "tab.map"))
            }
            .tabItem {
                Label(String(localized: "tab.map"), systemImage: "map")
            }

            // MARK: Lista (placeholder — feature session 2)
            NavigationStack {
                ContentUnavailableView(
                    String(localized: "tab.list"),
                    systemImage: "list.bullet",
                    description: Text("Em breve")
                )
                .navigationTitle(String(localized: "tab.list"))
            }
            .tabItem {
                Label(String(localized: "tab.list"), systemImage: "list.bullet")
            }

            // MARK: Favoritos (placeholder)
            NavigationStack {
                ContentUnavailableView(
                    String(localized: "tab.favorites"),
                    systemImage: "heart",
                    description: Text("Em breve")
                )
                .navigationTitle(String(localized: "tab.favorites"))
            }
            .tabItem {
                Label(String(localized: "tab.favorites"), systemImage: "heart")
            }

            // MARK: Perfil (placeholder)
            NavigationStack {
                ContentUnavailableView(
                    String(localized: "tab.profile"),
                    systemImage: "person.circle",
                    description: Text("Em breve")
                )
                .navigationTitle(String(localized: "tab.profile"))
            }
            .tabItem {
                Label(String(localized: "tab.profile"), systemImage: "person.circle")
            }
        }
    }
}

#Preview {
    MainTabView()
}
