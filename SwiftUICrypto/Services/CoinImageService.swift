//
//  CoinImageService.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 6/07/23.
//

import Foundation
import SwiftUI
import Combine

class CoinImageService {
    
    @Published var image: UIImage? = nil
    var cancellables = Set<AnyCancellable>()
    private let coin: CoinModel
    private let fileManager = LocalFileManager.instance
    private let folderName = "coin_images"
    private let imageName: String
    
    init(coin: CoinModel) {
        self.coin = coin
        self.imageName = coin.id
        getCoinImage()
        
    }
    
    private func getCoinImage() {
        if let saveImage = fileManager.getImage(imageName: imageName, folderName: folderName) {
            image = saveImage
            print("Retrieve image from file manager")
        } else {
            downloadCoinImage()
            print("Download image now")
        }
    }
    
    func downloadCoinImage() {
        
        guard let url = URL(string: coin.image) else { return }
        
        NetworkingManager.download(url: url)
            .tryMap({ (data) -> UIImage? in
                return UIImage(data: data)
            })
            .sink { (completion)  in
                NetworkingManager.handleCompletion(completion: completion)
            } receiveValue: { [weak self] (returnImage) in
                guard let self = self, let downloadImage = returnImage else { return }
                self.image = returnImage
                self.fileManager.saveImage(image: downloadImage, imageName: self.imageName, folderName: self.folderName)
            }
            .store(in: &cancellables)
    }
}
