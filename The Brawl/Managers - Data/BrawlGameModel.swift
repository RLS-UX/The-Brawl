//
//  BrawlGameModel.swift
//  The Brawl
//
//  Pont SwiftUI vers BrawlEngine, socle jour 1.
//  Les ecrans v1 ne l'utilisent pas encore : aucun changement visible
//  tant que le jour 2 ne branche pas le solo dessus.
//

import Foundation
import SwiftUI

final class BrawlGameModel: ObservableObject {
    @Published private(set) var game: BrawlGame
    @Published private(set) var lastMessage: String
    @Published private(set) var lastError: String?

    init(playerNames: [String] = ["Joueur 1", "Joueur 2"], botIDs: Set<Int> = []) {
        // Repli sur une partie 2 joueurs si les noms fournis sont invalides.
        self.game = (try? BrawlGame(playerNames: playerNames, botIDs: botIDs))
            ?? (try! BrawlGame(playerNames: ["Joueur 1", "Joueur 2"]))
        self.lastMessage = "A \(self.game.currentPlayer.name) de jouer."
        self.lastError = nil
    }

    var currentPlayer: BrawlPlayer { game.currentPlayer }
    var winner: BrawlPlayer? { game.winner }
    var isFinished: Bool { game.isFinished }

    func canPlay(_ action: BrawlAction) -> Bool {
        game.legalActions().contains(action)
    }

    func play(_ action: BrawlAction) {
        let card = Int.random(in: BrawlRules.cardRange)
        play(action, card: card)
    }

    // Version a carte imposee, pour les tests et le tutoriel scripté.
    func play(_ action: BrawlAction, card: Int) {
        do {
            let event = try game.apply(action, card: card)
            lastMessage = event.message
            lastError = nil
        } catch BrawlError.chargedPlayerMustAttack {
            lastError = "Tu as une charge en cours : tu dois attaquer."
        } catch BrawlError.invalidTarget {
            lastError = "Cible invalide."
        } catch BrawlError.gameAlreadyFinished {
            lastError = "La partie est terminee."
        } catch {
            lastError = "Action impossible."
        }
    }

    func reset(playerNames: [String], botIDs: Set<Int> = []) {
        guard let fresh = try? BrawlGame(playerNames: playerNames, botIDs: botIDs) else { return }
        game = fresh
        lastMessage = "Nouvelle partie. A \(game.currentPlayer.name) de jouer."
        lastError = nil
    }
}
