//
//  FetchView.swift
//  BBQuotes
//
//  Created by Gulchin Ibragimli on 08.03.25.
//

import SwiftUI

struct FetchView: View {
    @StateObject private var vm = ViewModel()
    @State var showCharacterInfo = false
    @State private var selectedImageUrl: URL?
    let show: String
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Image(show.removeCaseAndSpace())
                    .resizable()
                    .frame(width: geo.size.width * 2.7, height: geo.size.height * 1.2)
                
                VStack{
                    VStack{
                        Spacer(minLength: 60)
                        
                        switch(vm.status){
                        case .notStarted:
                            EmptyView()
                        case .fetching:
                            ProgressView()
                        case .successQuote:
                            Text("\"\(vm.quote.quote)\"")
                                .minimumScaleFactor(0.5)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .padding()
                                .background(.black.opacity(0.5))
                                .clipShape(.rect(cornerRadius: 25))
                                .padding(.horizontal)
                            
                            ZStack(alignment: .bottom) {
                                if let imageUrl = selectedImageUrl{
                                    AsyncImage(url: imageUrl){ image in
                                        image
                                            .resizable()
                                            .scaledToFill()
                                        
                                    } placeholder: {
                                        ProgressView()
                                    }
                                    .frame(width: geo.size.width/1.1, height: geo.size.height/1.8)
                                }
                                Text(vm.quote.character)
                                    .foregroundStyle(.white)
                                    .padding(10)
                                    .frame(maxWidth: .infinity)
                                    .background(.ultraThinMaterial)
                            }
                            .onAppear{
                                selectRandomImage()
                            }
                            .frame(width: geo.size.width/1.1, height: geo.size.height/1.8)
                            .clipShape(.rect(cornerRadius: 50))
                            
                            .onTapGesture {
                                showCharacterInfo.toggle()
                            }
                            
                        case .failed(let error):
                            Text(error.localizedDescription)
                        case .successEpisode:
                            EpisodeView(episode: vm.episode)
                        }
                        
                        
                        Spacer()
                    }
                    HStack{
                        Button{
                            Task{
                                await vm.getQuoteData(for: show)
                            }
                        }
                        label:{
                            Text("Get Random Quote")
                                .font(.title3)
                                .foregroundStyle(.white)
                                .padding()
                                .background(Color("\(show.removeSpaces())Button"))
                                .clipShape(.rect(cornerRadius: 7))
                                .shadow(color: Color("\(show.removeSpaces())Shadow"), radius: 2)
                        }
                        
                        Spacer(minLength: 20)
                        
                        Button{
                            Task{
                                await vm.getEpisode(for: show)
                            }
                        }
                        label:{
                            Text("Get Random Episode")
                                .font(.title3)
                                .foregroundStyle(.white)
                                .padding()
                                .background(Color("\(show.removeSpaces())Button"))
                                .clipShape(.rect(cornerRadius: 7))
                                .shadow(color: Color("\(show.removeSpaces())Shadow"), radius: 2)
                        }
                    }
                    .padding(.horizontal, 30)
                    Spacer(minLength: 95)
//                    .padding()
//                    Button{
//                        Task{
//                            await vm.getEpisode(for: show)
//                        }
//                    }
//                    label:{
//                        Text("Get Random Character")
//                            .font(.custom("Get Random Character", fixedSize: 16))
//                            .foregroundStyle(.white)
//                            .padding()
//                            .background(Color("\(show.removeSpaces())Button"))
//                            .clipShape(.rect(cornerRadius: 7))
//                            .shadow(color: Color("\(show.removeSpaces())Shadow"), radius: 2)
//                    }
//                    
//                    Spacer(minLength: 85)
                        
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .toolbarBackgroundVisibility(.visible, for: .tabBar)
        .sheet(isPresented: $showCharacterInfo){
            CharacterView(character: vm.character, show: show)
        }
        .task {
            if vm.status == .notStarted { 
                await vm.getQuoteData(for: show)
            }
        }
    }
    
    func selectRandomImage() {
        selectedImageUrl = vm.character.images.randomElement() // Randomly pick an image from the character's array
       }
}

#Preview {
    FetchView(show: Constants.bbName)
        .preferredColorScheme(.dark)
}

