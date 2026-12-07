private import XcodeProj

extension PBXProj {
    /// Xcode links the Swift package products in a target's `packageProductDependencies`, and
    /// so imparts their build settings (such as module maps), even when no build phase lists
    /// them. CocoaPods adds package products only there (React Native's `spm_dependency`, used
    /// by React Native Firebase), while the xcproj conversion keeps only products from build
    /// phases and target dependencies. Add the remaining products to the Frameworks build phase,
    /// which is what Xcode's own linkage does.
    func linkPackageProductDependencies() {
        for target in rootObject?.targets ?? [] {
            let products = target.packageProductDependencies ?? []
            let listed = target.buildPhases.flatMap { $0.files ?? [] }.compactMap(\.product)
            let missing = products.filter { product in !listed.contains { $0 === product } }
            guard !missing.isEmpty else { continue }

            let phase: PBXBuildPhase
            if let frameworks = target.buildPhases.first(where: { $0 is PBXFrameworksBuildPhase }) {
                phase = frameworks
            } else {
                phase = PBXFrameworksBuildPhase()
                add(object: phase)
                target.buildPhases.append(phase)
            }
            for product in missing {
                let buildFile = PBXBuildFile(product: product)
                add(object: buildFile)
                phase.files = (phase.files ?? []) + [buildFile]
            }
        }
    }
}
