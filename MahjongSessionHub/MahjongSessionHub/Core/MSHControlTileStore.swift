//
//  MSHControlTileStore.swift
//  MahjongSessionHub
//
//  Lets a UIControl carry an associated MSHTile payload (used by the tile picker).
//

import UIKit
import ObjectiveC

private var mshTileAssociationKey: UInt8 = 0

extension UIControl {

    func mshStoreTile(_ tile: MSHTile) {
        // Store the compact token; decode on read to avoid boxing the struct.
        objc_setAssociatedObject(self, &mshTileAssociationKey, tile.token,
                                 .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    func mshStoredTile() -> MSHTile? {
        guard let token = objc_getAssociatedObject(self, &mshTileAssociationKey) as? String else {
            return nil
        }
        return MSHTile(token: token)
    }
}
