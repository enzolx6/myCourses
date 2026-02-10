//
//  ContentView.swift
//  CoursesRayons
//
//  Created by Enzo Laurioux on 29/12/2025.
//
//
//        case "🥩 • Viandes et poissons": return .red
//        case "🥓 • Charcuterie et Traiteur": return.brown
//        case "🍏 • Fruits et Légumes": return .green
//        case "🥨 • Pains et Patisseries": return .brown
//        case "🧂 • Épicerie salée": return .gray
//        case "🍫 • Épicerie sucrée": return.red
//        case "🍜 • Asiatique": return.yellow
//        case "🧃 • Boissons": return .green
//        case "🥛 • Produits laitiers": return .gray
//        case "🧊 • Surgelés": return.blue
//        case "🧼 • Entretien et Nettoyage": return.green
//        case "🪞 • Hygiène et Beauté": return.yellow
//        case "🐈 • Animalerie": return.brown

import SwiftUI

// Header
struct MinimalHeader: View {
    var body: some View {
        ZStack {
            // Dégradé violet → bleu
            LinearGradient(
                colors: [Color.purple, Color.blue],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .cornerRadius(50, corners: [.bottomLeft, .bottomRight])
            
            
            Text("myCourses")
                .font(.largeTitle.bold())
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 2)
        }
        .frame(height: 100)
        .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 3)
        .background(Color.clear)
    }
}

// Extension pour arrondir seulement certains coins
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct ContentView: View {

    @State private var rayons: [String] = [
        "🥩 • Viandes et poissons",
        "🥓 • Charcuterie et Traiteur",
        "🍏 • Fruits et Légumes",
        "🥨 • Pains et Patisseries",
        "🧂 • Épicerie salée",
        "🍫 • Épicerie sucrée",
        "🍜 • Asiatique",
        "🧃 • Boissons",
        "🥛 • Produits laitiers",
        "🧊 • Surgelés",
        "🧼 • Entretien et Nettoyage",
        "🪞 • Hygiène et Beauté",
        "🐈 • Animalerie"
    ]

    @State private var articlesDict: [String: [String]] = [:]
    @State private var afficherPopup = false
    @State private var nouvelArticle = ""
    @State private var articleSupprime: String? = nil
    @State private var boutonPop = false

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 0) {

                // Header
                MinimalHeader()

                // Liste des rayons et articles
                List {
                    ForEach(rayons, id: \.self) { rayon in
                        Section(
                            header:
                                Text(rayon)
                                .foregroundColor(couleurPour(rayon: rayon))
                                .font(.headline)
                        ) {
                            ForEach(articlesDict[rayon] ?? [], id: \.self) { article in
                                HStack {
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            articleSupprime = article
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                            supprimerArticle(rayon: rayon, article: article)
                                            articleSupprime = nil
                                        }
                                    } label: {
                                        Image(systemName: "circle")
                                            .foregroundColor(.secondary)
                                    }

                                    Text(article)
                                        .foregroundColor(.primary)
                                        .opacity(articleSupprime == article ? 0 : 1)
                                        .scaleEffect(articleSupprime == article ? 0.7 : 1)
                                    
                                    Spacer()
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }

        // Bouton bas flottant
        .safeAreaInset(edge: .bottom) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                    boutonPop = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    boutonPop = false
                    afficherPopup = true
                }
            } label: {
                Text("Ajouter un produit")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .cornerRadius(16)
                    .scaleEffect(boutonPop ? 1.1 : 1.0)
                    .padding(.horizontal)
            }
            .padding(.bottom, 10)
            .background(.ultraThinMaterial)
        }

        // Popup ajout
        .sheet(isPresented: $afficherPopup) {
            VStack(spacing: 20) {
                Text("Nouveau produit")
                    .font(.title2.bold())

                TextField("Nom du produit", text: $nouvelArticle)
                    .textFieldStyle(.roundedBorder)

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(rayons, id: \.self) { rayon in
                            Button {
                                ajouterArticle(rayon: rayon)
                                afficherPopup = false
                            } label: {
                                Text(rayon)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.secondary.opacity(0.1))
                                    .cornerRadius(12)
                            }
                        }
                    }
                }

                Button("Annuler") {
                    afficherPopup = false
                }
                .foregroundColor(.red)
            }
            .padding()
            .presentationDetents([.medium])
        }

        .onAppear {
            chargerTousLesArticles()
        }
    }

    // Logique
    func ajouterArticle(rayon: String) {
        let trimmed = nouvelArticle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        articlesDict[rayon, default: []].append(trimmed)
        UserDefaults.standard.set(articlesDict[rayon], forKey: "articles_\(rayon)")
        nouvelArticle = ""
    }

    func supprimerArticle(rayon: String, article: String) {
        articlesDict[rayon]?.removeAll { $0 == article }
        UserDefaults.standard.set(articlesDict[rayon], forKey: "articles_\(rayon)")
    }

    func chargerTousLesArticles() {
        for rayon in rayons {
            articlesDict[rayon] =
                UserDefaults.standard.stringArray(forKey: "articles_\(rayon)") ?? []
        }
    }

    // Couleurs
    func couleurPour(rayon: String) -> Color {
        switch rayon {
        case "🥩 • Viandes et poissons": return .red
        case "🥓 • Charcuterie et Traiteur": return .brown
        case "🍏 • Fruits et Légumes": return .green
        case "🥨 • Pains et Patisseries": return .brown
        case "🧂 • Épicerie salée": return .gray
        case "🍫 • Épicerie sucrée": return .red
        case "🍜 • Asiatique": return .yellow
        case "🧃 • Boissons": return .green
        case "🥛 • Produits laitiers": return .gray
        case "🧊 • Surgelés": return .blue
        case "🧼 • Entretien et Nettoyage": return .green
        case "🪞 • Hygiène et Beauté": return .yellow
        case "🐈 • Animalerie": return .brown
        default: return .gray
        }
    }
}
