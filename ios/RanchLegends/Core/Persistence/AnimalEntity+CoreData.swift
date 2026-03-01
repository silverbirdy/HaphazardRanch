import CoreData
import Foundation

@objc(AnimalEntity)
public class AnimalEntity: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var speciesId: String
    @NSManaged public var name: String
    @NSManaged public var nickname: String?
    @NSManaged public var grade: String
    @NSManaged public var size: String
    @NSManaged public var colorVariant: String
    @NSManaged public var level: Int16
    @NSManaged public var happiness: Double
    @NSManaged public var stamina: Double
    @NSManaged public var bond: Double
    @NSManaged public var growthStage: String
    @NSManaged public var parentAId: UUID?
    @NSManaged public var parentBId: UUID?
    @NSManaged public var itemUsedId: String?
    @NSManaged public var generation: Int16
    @NSManaged public var lineageDepth: Int16
    @NSManaged public var variantGene: String?
    @NSManaged public var purityScore: Double
    @NSManaged public var discoveredAt: Date
    @NSManaged public var isOnMarketplace: Bool
    @NSManaged public var hybridSpriteDefData: Data?
}

extension AnimalEntity {
    func toAnimal() -> Animal {
        Animal(
            id: id,
            speciesId: speciesId,
            name: name,
            nickname: nickname,
            grade: AnimalGrade(rawValue: grade) ?? .common,
            size: SizeTier(rawValue: size) ?? .normal,
            colorVariant: ColorVariant(rawValue: colorVariant) ?? .normal,
            level: Int(level),
            happiness: happiness,
            stamina: stamina,
            bond: bond,
            growthStage: GrowthStage(rawValue: growthStage) ?? .egg,
            parentAId: parentAId,
            parentBId: parentBId,
            itemUsedId: itemUsedId,
            generation: Int(generation),
            lineageDepth: Int(lineageDepth),
            variantGene: variantGene,
            purityScore: purityScore,
            discoveredAt: discoveredAt,
            isOnMarketplace: isOnMarketplace,
            hybridSpriteDef: hybridSpriteDefData.flatMap { try? JSONDecoder().decode(HybridSpriteDef.self, from: $0) }
        )
    }

    func update(from animal: Animal) {
        id = animal.id
        speciesId = animal.speciesId
        name = animal.name
        nickname = animal.nickname
        grade = animal.grade.rawValue
        size = animal.size.rawValue
        colorVariant = animal.colorVariant.rawValue
        level = Int16(animal.level)
        happiness = animal.happiness
        stamina = animal.stamina
        bond = animal.bond
        growthStage = animal.growthStage.rawValue
        parentAId = animal.parentAId
        parentBId = animal.parentBId
        itemUsedId = animal.itemUsedId
        generation = Int16(animal.generation)
        lineageDepth = Int16(animal.lineageDepth)
        variantGene = animal.variantGene
        purityScore = animal.purityScore
        discoveredAt = animal.discoveredAt
        isOnMarketplace = animal.isOnMarketplace
        hybridSpriteDefData = animal.hybridSpriteDef.flatMap { try? JSONEncoder().encode($0) }
    }
}
