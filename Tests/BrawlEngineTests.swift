//
//  BrawlEngineTests.swift
//  The Brawl
//
//  Tests du moteur jour 1. Le projet v1 n'a pas de cible de tests :
//  creer une cible Unit Testing dans Xcode, y ajouter ce fichier
//  et BrawlEngine.swift, puis lancer Product > Test.
//  Ne pas ajouter ce fichier a la cible de l'application.
//

import XCTest
@testable import The_Brawl

final class BrawlEngineTests: XCTestCase {

    func testStartingStateMatchesWebRules() throws {
        let game = try BrawlGame(playerNames: ["A", "B"])
        XCTAssertEqual(game.players[0].health, 30)
        XCTAssertEqual(game.players[0].shield, 4)
        XCTAssertEqual(game.players[0].charge, 0)
        XCTAssertEqual(game.currentPlayer.id, 0)
    }

    func testPlayerCountBounds() {
        XCTAssertThrowsError(try BrawlGame(playerNames: ["Solo"]))
        XCTAssertThrowsError(try BrawlGame(playerNames: ["1", "2", "3", "4", "5", "6", "7"]))
        XCTAssertNoThrow(try BrawlGame(playerNames: ["1", "2", "3", "4", "5", "6"]))
    }

    func testChangeShieldAndTurnAdvance() throws {
        var game = try BrawlGame(playerNames: ["A", "B"])
        let event = try game.apply(.changeShield, card: 9)
        XCTAssertEqual(game.players[0].shield, 9)
        XCTAssertEqual(event.damage, 0)
        XCTAssertEqual(game.currentPlayer.id, 1)
    }

    func testChargeValueHiddenInMessageAndAttackMandatory() throws {
        var game = try BrawlGame(playerNames: ["A", "B"])
        let event = try game.apply(.charge, card: 11)
        XCTAssertFalse(event.message.contains("11"))
        _ = try game.apply(.changeShield, card: 4)
        XCTAssertThrowsError(try game.apply(.changeShield, card: 8)) { error in
            XCTAssertEqual(error as? BrawlError, .chargedPlayerMustAttack)
        }
        XCTAssertEqual(game.legalActions(), [.attack(targetID: 1)])
    }

    func testAttackDamageAndDefenderChargeLost() throws {
        var game = try BrawlGame(players: [
            BrawlPlayer(id: 0, name: "A"),
            BrawlPlayer(id: 1, name: "B", shield: 4, charge: 7)
        ])
        let event = try game.apply(.attack(targetID: 1), card: 10)
        XCTAssertEqual(event.damage, 6)
        XCTAssertTrue(event.defenderChargeLost)
        XCTAssertEqual(game.players[1].health, 24)
        XCTAssertEqual(game.players[1].charge, 0)
        XCTAssertEqual(game.players[0].damageDealt, 6)
    }

    func testBlockedAttackKeepsDefenderCharge() throws {
        var game = try BrawlGame(players: [
            BrawlPlayer(id: 0, name: "A"),
            BrawlPlayer(id: 1, name: "B", shield: 12, charge: 7)
        ])
        let event = try game.apply(.attack(targetID: 1), card: 12)
        XCTAssertTrue(event.blocked)
        XCTAssertEqual(event.damage, 0)
        XCTAssertEqual(game.players[1].health, 30)
        XCTAssertEqual(game.players[1].charge, 7)
    }

    func testSabotageAndInvalidTargets() throws {
        var game = try BrawlGame(playerNames: ["A", "B", "C"])
        _ = try game.apply(.sabotage(targetID: 2), card: 2)
        XCTAssertEqual(game.players[2].shield, 2)
        XCTAssertThrowsError(try game.apply(.attack(targetID: 1), card: 5))
    }

    func testEliminationWinnerAndScore() throws {
        var game = try BrawlGame(players: [
            BrawlPlayer(id: 0, name: "A"),
            BrawlPlayer(id: 1, name: "B", health: 3, shield: 1)
        ])
        let event = try game.apply(.attack(targetID: 1), card: 12)
        XCTAssertEqual(event.eliminatedID, 1)
        XCTAssertEqual(game.winner?.id, 0)
        XCTAssertTrue(game.isFinished)
        // 3 degats effectifs x5 + 1 elimination x50 + 30 PV x2 + 100 victoire.
        XCTAssertEqual(game.players[0].score(isWinner: true), 225)
        XCTAssertThrowsError(try game.apply(.changeShield, card: 5))
    }

    func testDeadPlayersSkippedInTurnOrder() throws {
        var game = try BrawlGame(players: [
            BrawlPlayer(id: 0, name: "A"),
            BrawlPlayer(id: 1, name: "B", health: 0),
            BrawlPlayer(id: 2, name: "C")
        ])
        _ = try game.apply(.changeShield, card: 6)
        XCTAssertEqual(game.currentPlayer.id, 2)
    }

    func testInvalidCardRejected() throws {
        var game = try BrawlGame(playerNames: ["A", "B"])
        XCTAssertThrowsError(try game.apply(.changeShield, card: 0))
        XCTAssertThrowsError(try game.apply(.changeShield, card: 13))
    }
}
