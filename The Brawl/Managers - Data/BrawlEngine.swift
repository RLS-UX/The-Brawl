//
//  BrawlEngine.swift
//  The Brawl
//
//  Socle jour 1, nuit du 26 decembre 2026.
//  Moteur pur, sans SwiftUI, regles alignees sur la web app :
//  30 PV, bouclier initial 4, cartes 1 a 12, charge perdue si
//  degats encaisses, attaque obligatoire quand on est charge.
//

import Foundation

struct BrawlPlayer: Identifiable, Equatable, Codable {
    let id: Int
    var name: String
    var isBot: Bool
    var health: Int
    var shield: Int
    var charge: Int
    var damageDealt: Int
    var eliminations: Int

    var isAlive: Bool { health > 0 }
    var hasCharge: Bool { charge > 0 }

    init(id: Int, name: String, isBot: Bool = false,
         health: Int = BrawlRules.startingHealth,
         shield: Int = BrawlRules.startingShield,
         charge: Int = 0) {
        self.id = id
        self.name = name
        self.isBot = isBot
        self.health = health
        self.shield = shield
        self.charge = charge
        self.damageDealt = 0
        self.eliminations = 0
    }

    func score(isWinner: Bool) -> Int {
        damageDealt * 5 + eliminations * 50 + max(0, health) * 2 + (isWinner ? 100 : 0)
    }
}

enum BrawlRules {
    static let startingHealth = 30
    static let startingShield = 4
    static let cardRange = 1...12
    static let minPlayers = 2
    static let maxPlayers = 6

    static let frenchRules: [String] = [
        "Chaque joueur commence avec 30 points de vie et un bouclier de 4.",
        "Changer mon bouclier : ton bouclier prend la valeur d'une carte tiree entre 1 et 12.",
        "Charger : tu prepares une attaque cachee, carte entre 1 et 12.",
        "Saboter le bouclier : le bouclier d'un adversaire prend une nouvelle valeur entre 1 et 12.",
        "Attaquer : carte entre 1 et 12, plus ta charge si tu en as une. Les degats sont la puissance moins le bouclier adverse, si elle le depasse.",
        "Si tu encaisses des degats, tu perds ta charge. Si ton bouclier bloque tout, elle tient.",
        "Quand tu es charge, tu dois attaquer a ton tour."
    ]
}

enum BrawlAction: Equatable {
    case changeShield
    case charge
    case sabotage(targetID: Int)
    case attack(targetID: Int)

    var needsTarget: Bool {
        switch self {
        case .sabotage, .attack: return true
        case .changeShield, .charge: return false
        }
    }
}

enum BrawlError: Error, Equatable {
    case invalidPlayerCount
    case gameAlreadyFinished
    case invalidCard
    case chargedPlayerMustAttack
    case invalidTarget
}

struct BrawlEvent: Equatable {
    let turn: Int
    let actorID: Int
    let action: BrawlAction
    let card: Int
    let damage: Int
    let blocked: Bool
    let defenderChargeLost: Bool
    let eliminatedID: Int?
    let message: String
}

struct BrawlGame: Equatable {
    private(set) var players: [BrawlPlayer]
    private(set) var currentPlayerIndex: Int
    private(set) var turn: Int
    private(set) var events: [BrawlEvent]

    init(playerNames: [String], botIDs: Set<Int> = []) throws {
        guard (BrawlRules.minPlayers...BrawlRules.maxPlayers).contains(playerNames.count) else {
            throw BrawlError.invalidPlayerCount
        }
        self.players = playerNames.enumerated().map { index, name in
            BrawlPlayer(id: index, name: name, isBot: botIDs.contains(index))
        }
        self.currentPlayerIndex = 0
        self.turn = 1
        self.events = []
    }

    init(players: [BrawlPlayer], currentPlayerIndex: Int = 0, turn: Int = 1) throws {
        guard (BrawlRules.minPlayers...BrawlRules.maxPlayers).contains(players.count),
              players.indices.contains(currentPlayerIndex) else {
            throw BrawlError.invalidPlayerCount
        }
        self.players = players
        self.currentPlayerIndex = currentPlayerIndex
        self.turn = turn
        self.events = []
    }

    var currentPlayer: BrawlPlayer { players[currentPlayerIndex] }
    var alivePlayers: [BrawlPlayer] { players.filter { $0.isAlive } }
    var winner: BrawlPlayer? { alivePlayers.count == 1 ? alivePlayers.first : nil }
    var isFinished: Bool { winner != nil }

    func legalActions() -> [BrawlAction] {
        guard !isFinished else { return [] }
        let targets = alivePlayers.filter { $0.id != currentPlayer.id }
        if currentPlayer.hasCharge {
            return targets.map { .attack(targetID: $0.id) }
        }
        return [.changeShield, .charge]
            + targets.map { .sabotage(targetID: $0.id) }
            + targets.map { .attack(targetID: $0.id) }
    }

    // La carte est injectee pour rendre le moteur testable sans hasard.
    // L'interface tire une carte 1 a 12 puis appelle cette fonction.
    @discardableResult
    mutating func apply(_ action: BrawlAction, card: Int) throws -> BrawlEvent {
        guard !isFinished else { throw BrawlError.gameAlreadyFinished }
        guard BrawlRules.cardRange.contains(card) else { throw BrawlError.invalidCard }
        if currentPlayer.hasCharge {
            guard case .attack = action else { throw BrawlError.chargedPlayerMustAttack }
        }

        let actorIndex = currentPlayerIndex
        let actor = players[actorIndex]
        var damage = 0
        var blocked = false
        var defenderChargeLost = false
        var eliminatedID: Int? = nil
        let message: String

        switch action {
        case .changeShield:
            players[actorIndex].shield = card
            message = "\(actor.name) change son bouclier : il vaut maintenant \(card)."

        case .charge:
            players[actorIndex].charge = card
            // La valeur de la charge reste cachee aux autres joueurs.
            message = "\(actor.name) charge une attaque."

        case .sabotage(let targetID):
            let targetIndex = try validTargetIndex(targetID, actorID: actor.id)
            players[targetIndex].shield = card
            message = "\(actor.name) sabote le bouclier de \(players[targetIndex].name) : il retombe a \(card)."

        case .attack(let targetID):
            let targetIndex = try validTargetIndex(targetID, actorID: actor.id)
            let savedCharge = players[actorIndex].charge
            let power = card + savedCharge
            players[actorIndex].charge = 0
            let targetShield = players[targetIndex].shield
            if power > targetShield {
                damage = power - targetShield
                let effective = min(damage, players[targetIndex].health)
                players[targetIndex].health = max(0, players[targetIndex].health - damage)
                players[actorIndex].damageDealt += effective
                defenderChargeLost = players[targetIndex].charge > 0
                players[targetIndex].charge = 0
                if !players[targetIndex].isAlive {
                    eliminatedID = players[targetIndex].id
                    players[actorIndex].eliminations += 1
                }
                let chargeText = savedCharge > 0 ? " + charge" : ""
                message = "\(actor.name) attaque \(players[targetIndex].name) : \(card)\(chargeText) contre bouclier \(targetShield), \(damage) degats."
            } else {
                blocked = true
                message = "\(actor.name) attaque \(players[targetIndex].name), mais le bouclier \(targetShield) bloque tout. Aucun degat."
            }
        }

        let event = BrawlEvent(
            turn: turn,
            actorID: actor.id,
            action: action,
            card: card,
            damage: damage,
            blocked: blocked,
            defenderChargeLost: defenderChargeLost,
            eliminatedID: eliminatedID,
            message: message
        )
        events.append(event)
        turn += 1
        advanceTurn()
        return event
    }

    private func validTargetIndex(_ targetID: Int, actorID: Int) throws -> Int {
        guard targetID != actorID,
              let index = players.firstIndex(where: { $0.id == targetID }),
              players[index].isAlive else {
            throw BrawlError.invalidTarget
        }
        return index
    }

    private mutating func advanceTurn() {
        guard !isFinished else { return }
        var next = currentPlayerIndex
        repeat {
            next = (next + 1) % players.count
        } while !players[next].isAlive
        currentPlayerIndex = next
    }
}
