//
//  SplashView.swift
//  CoursesRayons
//
//  Created by Enzo Laurioux on 29/12/2025.
//
import SwiftUI

struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var xOffset: CGFloat
    var yOffset: CGFloat
}

struct SplashView: View {
    @Binding var isActive: Bool
    @State private var progress: CGFloat = 0.0
    @State private var scaleLogo: CGFloat = 0.8
    @State private var pulse = false
    @State private var particles: [Particle] = []
    
    var body: some View {
        ZStack {
            // Fond dégradé animé
            LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.purple]),
                           startPoint: pulse ? .topLeading : .bottomTrailing,
                           endPoint: pulse ? .bottomTrailing : .topLeading)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: pulse)
            
            // Particules animées
            ForEach(particles) { particle in
                Circle()
                    .frame(width: particle.size, height: particle.size)
                    .foregroundColor(.white)
                    .opacity(particle.opacity)
                    .position(x: particle.x + particle.xOffset, y: particle.y + particle.yOffset)
            }
            
            VStack(spacing: 40) {
                // Logo qui grossit
                Image("LogoApp")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .scaleEffect(scaleLogo)
                    .animation(.easeOut(duration: 1.3), value: scaleLogo)
                
                // Texte
                Text("myCourses")
                    .font(.title2)
                    .foregroundColor(.white)
                    .bold()
                
                // Barre de progression glow
                ZStack(alignment: .leading) {
                    Capsule()
                        .frame(width: 250, height: 20)
                        .foregroundColor(Color.white.opacity(0.3))
                    
                    Capsule()
                        .frame(width: 250 * progress, height: 20)
                        .foregroundColor(.white)
                        .shadow(color: .white.opacity(0.6), radius: 8)
                        .animation(.linear(duration: 1.0), value: progress)
                }
            }
        }
        .onAppear {
            pulse = true
            scaleLogo = 1.2
            
            // Générer des particules avec offsets initiaux
            particles = (0..<20).map { _ in
                Particle(
                    x: 150,
                    y: 200,
                    size: CGFloat.random(in: 4...10),
                    opacity: Double.random(in: 0.3...0.8),
                    xOffset: CGFloat.random(in: -50...50),
                    yOffset: CGFloat.random(in: -50...50)
                )
            }
            
            // Animation des offsets pour mouvement des particules
            for i in particles.indices {
                let xMove = CGFloat.random(in: -30...30)
                let yMove = CGFloat.random(in: -30...30)
                withAnimation(.easeOut(duration: 1.3)) {
                    particles[i].xOffset += xMove
                    particles[i].yOffset += yMove
                    particles[i].opacity = 0
                }
            }
            
            // Animation de progression sur 1.3 seconde
            withAnimation(.linear(duration: 1.3)) {
                progress = 1.0
            }
            
            // Transition vers ContentView après 1 seconde
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                withAnimation {
                    isActive = true
                }
            }
        }
    }
}

struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView(isActive: .constant(false))
    }
}
