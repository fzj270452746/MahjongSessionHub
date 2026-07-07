//
//  MSHPersistence.swift
//  MahjongSessionHub
//
//  Thin Core Data stack wrapper shared by the service layer.
//

import CoreData

final class MSHPersistence {

    static let shared = MSHPersistence()

    let container: NSPersistentContainer

    var context: NSManagedObjectContext { container.viewContext }

    private init() {
        container = NSPersistentContainer(name: "MahjongSessionHub")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                // In-app data store failure — log and continue with an empty store.
                NSLog("MSH Core Data load error: \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    @discardableResult
    func save() -> Bool {
        guard context.hasChanges else { return true }
        do {
            try context.save()
            return true
        } catch {
            NSLog("MSH Core Data save error: \(error)")
            context.rollback()
            return false
        }
    }
}
