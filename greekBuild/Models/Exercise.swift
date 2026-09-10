//
//  Exercise.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/4/26.
//

import Foundation
import Foundation

/// Represents the schema aligned with free-exercise-db
public struct Exercise: Identifiable, Codable, Hashable {
    public let id: String
    public let name: String
    public let force: Force?
    public let level: Level
    public let mechanic: Mechanic?
    public let equipment: Equipment?
    public let primaryMuscles: [String]
    public let secondaryMuscles: [String]
    public let instructions: [String]
    public let category: Category
    public let images: [String] // Array of image asset names or URLs
    
    public enum Force: String, Codable, Hashable {
        case pull = "pull"
        case push = "push"
        case staticForce = "static"
    }
    
    public enum Level: String, Codable, Hashable {
        case beginner = "beginner"
        case intermediate = "intermediate"
        case expert = "expert"
    }
    
    public enum Mechanic: String, Codable, Hashable {
        case compound = "compound"
        case isolation = "isolation"
    }
    
    public enum Equipment: String, Codable, Hashable {
        case bodyOnly = "body only"
        case machine = "machine"
        case other = "other"
        case foamRoll = "foam roll"
        case kettlebells = "kettlebells"
        case dumbbell = "dumbbell"
        case cable = "cable"
        case barbell = "barbell"
        case bands = "bands"
        case medicineBall = "medicine ball"
        case exerciseBall = "exercise ball"
        case eZCurlBar = "e-z curl bar"
    }
    
    public enum Category: String, Codable, Hashable {
        case strength = "strength"
        case stretching = "stretching"
        case plyometrics = "plyometrics"
        case strongman = "strongman"
        case powerlifting = "powerlifting"
        case cardio = "cardio"
        case olympicWeightlifting = "olympic weightlifting"
    }
}
