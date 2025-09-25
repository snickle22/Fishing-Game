//
//  MotionManager.swift
//  Fishing Game
//
//  Created by Samantha Nickle on 9/16/25.
//

import CoreMotion

/// Singleton wrapper around CMMotionManager
class MotionManager {
    static let shared = CMMotionManager()
    private init() {}
}
