import SceneKit

// MARK: - SCNVector3 Arithmetic Operators

extension SCNVector3 {

    // MARK: - Addition

    static func + (lhs: SCNVector3, rhs: SCNVector3) -> SCNVector3 {
        SCNVector3(lhs.x + rhs.x, lhs.y + rhs.y, lhs.z + rhs.z)
    }

    static func += (lhs: inout SCNVector3, rhs: SCNVector3) {
        lhs = lhs + rhs
    }

    // MARK: - Subtraction

    static func - (lhs: SCNVector3, rhs: SCNVector3) -> SCNVector3 {
        SCNVector3(lhs.x - rhs.x, lhs.y - rhs.y, lhs.z - rhs.z)
    }

    static func -= (lhs: inout SCNVector3, rhs: SCNVector3) {
        lhs = lhs - rhs
    }

    // MARK: - Negation

    static prefix func - (vector: SCNVector3) -> SCNVector3 {
        SCNVector3(-vector.x, -vector.y, -vector.z)
    }

    // MARK: - Scalar Multiplication

    static func * (vector: SCNVector3, scalar: Float) -> SCNVector3 {
        SCNVector3(vector.x * scalar, vector.y * scalar, vector.z * scalar)
    }

    static func * (scalar: Float, vector: SCNVector3) -> SCNVector3 {
        vector * scalar
    }

    static func *= (vector: inout SCNVector3, scalar: Float) {
        vector = vector * scalar
    }

    // MARK: - Scalar Division

    static func / (vector: SCNVector3, scalar: Float) -> SCNVector3 {
        guard scalar != 0 else {
            assertionFailure("SCNVector3 division by zero")
            return .zero
        }
        return SCNVector3(vector.x / scalar, vector.y / scalar, vector.z / scalar)
    }

    static func /= (vector: inout SCNVector3, scalar: Float) {
        vector = vector / scalar
    }

    // MARK: - Component-wise Multiplication

    static func * (lhs: SCNVector3, rhs: SCNVector3) -> SCNVector3 {
        SCNVector3(lhs.x * rhs.x, lhs.y * rhs.y, lhs.z * rhs.z)
    }
}

// MARK: - SCNVector3 Properties and Methods

extension SCNVector3 {

    /// The magnitude (length) of the vector.
    var length: Float {
        sqrt(x * x + y * y + z * z)
    }

    /// The squared magnitude of the vector. Avoids the sqrt for comparison purposes.
    var lengthSquared: Float {
        x * x + y * y + z * z
    }

    /// Returns a unit vector pointing in the same direction, or zero if the length is zero.
    var normalized: SCNVector3 {
        let len = length
        guard len > .ulpOfOne else { return .zero }
        return self / len
    }

    /// The Euclidean distance from this point to another.
    func distance(to other: SCNVector3) -> Float {
        (self - other).length
    }

    /// The squared Euclidean distance from this point to another.
    func distanceSquared(to other: SCNVector3) -> Float {
        (self - other).lengthSquared
    }

    /// Linearly interpolates between this vector and the target by factor `t` (clamped to 0...1).
    func lerp(to target: SCNVector3, t: Float) -> SCNVector3 {
        let clamped = min(max(t, 0), 1)
        return self + (target - self) * clamped
    }

    /// The dot product of this vector with another.
    func dot(_ other: SCNVector3) -> Float {
        x * other.x + y * other.y + z * other.z
    }

    /// The cross product of this vector with another.
    func cross(_ other: SCNVector3) -> SCNVector3 {
        SCNVector3(
            y * other.z - z * other.y,
            z * other.x - x * other.z,
            x * other.y - y * other.x
        )
    }

    /// Returns the angle in radians between this vector and another.
    func angle(to other: SCNVector3) -> Float {
        let denom = length * other.length
        guard denom > .ulpOfOne else { return 0 }
        let cosAngle = min(max(dot(other) / denom, -1), 1)
        return acos(cosAngle)
    }

    /// Returns a vector with each component clamped to the given range.
    func clamped(min minVec: SCNVector3, max maxVec: SCNVector3) -> SCNVector3 {
        SCNVector3(
            min(max(x, minVec.x), maxVec.x),
            min(max(y, minVec.y), maxVec.y),
            min(max(z, minVec.z), maxVec.z)
        )
    }
}

// MARK: - Static Direction Constants

extension SCNVector3 {

    /// The zero vector (0, 0, 0).
    static let zero = SCNVector3(0, 0, 0)

    /// The up direction (0, 1, 0).
    static let up = SCNVector3(0, 1, 0)

    /// The down direction (0, -1, 0).
    static let down = SCNVector3(0, -1, 0)

    /// The forward direction (0, 0, -1) following SceneKit convention.
    static let forward = SCNVector3(0, 0, -1)

    /// The backward direction (0, 0, 1).
    static let backward = SCNVector3(0, 0, 1)

    /// The right direction (1, 0, 0).
    static let right = SCNVector3(1, 0, 0)

    /// The left direction (-1, 0, 0).
    static let left = SCNVector3(-1, 0, 0)

    /// A unit vector with all components equal to 1.
    static let one = SCNVector3(1, 1, 1)
}

// MARK: - CustomStringConvertible

extension SCNVector3: @retroactive CustomStringConvertible {
    public var description: String {
        String(format: "SCNVector3(%.3f, %.3f, %.3f)", x, y, z)
    }
}
