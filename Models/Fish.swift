//
//  Fish.swift
//  Fishing Game
//
//  Created by Samantha Nickle on 9/16/25.
//


import Foundation

struct Fish {
    let name: String
    let emoji: String
    let rarity: Double //lower is rarer
}

let fishTypes = [
    Fish(name: "Bluegill", emoji: "🐟", rarity: 0.5),
    Fish(name: "Salmon", emoji: "🐠", rarity: 0.3),
    Fish(name: "Shark", emoji: "🦈", rarity: 0.15),
    Fish(name: "Legendary Whale", emoji: "🐋", rarity: 0.05)
]

