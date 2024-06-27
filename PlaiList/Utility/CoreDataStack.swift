//
//  CoreDataStack.swift
//  PlaiList
//
//  Created by Bekir AKIN on 3.06.2024.
//

import SwiftUI
import CoreData

class CoreDataStack: ObservableObject {
    static let shared = CoreDataStack()

    // Create a persistent container as a lazy variable to defer instantiation until its first use.
    lazy var persistentContainer:  NSPersistentCloudKitContainer = {

        // Pass the data model filename to the container’s initializer.
        let container = NSPersistentCloudKitContainer(name: "DataModel")

        // Load any persistent stores, which creates a store if none exists.
        container.loadPersistentStores { _, error in
            if let error {
                // Handle the error appropriately. However, it's useful to use
                // `fatalError(_:file:line:)` during development.
                fatalError("Failed to load persistent stores: \(error.localizedDescription)")
            }
        }
        return container
    }()

    private init() { }

    func save() {
        // Verify that the context has uncommitted changes.
        guard persistentContainer.viewContext.hasChanges else { return }

        do {
            // Attempt to save changes.
            try persistentContainer.viewContext.save()
        } catch {
            // Handle the error appropriately.
            print("Failed to save the context:", error.localizedDescription)
        }
    }

    func savePlaylist(title: String, prompt: String, id: UUID, items: [PlaylistItem]) {
        let context = persistentContainer.viewContext
        let playlist = PlaylistEntity(context: context)
        playlist.title = title
        playlist.prompt = prompt
        playlist.insertDate = Date()
        playlist.playlistId = id.uuidString
        items.forEach { item in
            let playlistItem = PlaylistItemEntity(context: context)
            playlistItem.album = item.album
            playlistItem.artist = item.artist
            playlistItem.song = item.song
            playlistItem.ownerId = id.uuidString
            playlistItem.owner = playlist
        }
        save()
    }

    func deleteSaved(playlistId: String) {
        do {
            let request = PlaylistEntity.fetchRequest()
            request.predicate = NSPredicate(format: "playlistId MATCHES %@", playlistId)
            request.fetchLimit = 1
            guard let playlist = try persistentContainer.viewContext.fetch(request).first else { return }
            try persistentContainer.viewContext.delete(playlist)
        }catch {
            print("Failed to fetch the context:", error.localizedDescription)
        }
        save()
    }

    func fetchPlaylists() -> [PlaylistEntity] {
        let request = PlaylistEntity.fetchRequest()
        request.fetchLimit = 40
        do {
         return try persistentContainer.viewContext.fetch(request)
        } catch {
            print("Failed to fetch the context:", error.localizedDescription)
        }
        return []
    }

    func fetchPlaylistItems(id: UUID) -> [PlaylistItemEntity] {
        let request = PlaylistItemEntity.fetchRequest()
        request.predicate = NSPredicate(format: "ownerId MATCHES %@", id.uuidString)
        request.fetchLimit = 40
        do {
         return try persistentContainer.viewContext.fetch(request)
        } catch {
            print("Failed to fetch the context:", error.localizedDescription)
        }
        return []
    }
}
