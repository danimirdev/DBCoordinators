//
//  CoordinatorTopSearch.swift
//  Coordinators
//
//  Created by Danimir Bermudez Villasmil on 15/4/26.
//

public extension AnyCoordinator {

    /// Returns the visually top-most active coordinator in this
    /// coordinator's subtree.
    ///
    /// Resolution order (see `data-model.md`):
    /// 1. Modally-presented child — if the current node's
    ///    `navigationContext.presentedChild` matches any child's
    ///    `presentationIdentity`, recurse into that child.
    /// 2. Tab-aware — if the node is a `TabContainerCoordinator`,
    ///    recurse into the selected child.
    /// 3. Last-added child otherwise.
    ///
    /// Cycle-safe via an `ObjectIdentifier` visited set.
    func findTop() -> AnyCoordinator {
        findTopInternal(visited: [])
    }
}

private extension AnyCoordinator {

    func findTopInternal(visited: Set<ObjectIdentifier>) -> AnyCoordinator {
        let id = ObjectIdentifier(self)
        if visited.contains(id) { return self }
        var visited = visited
        visited.insert(id)

        // 1. Modal precedence.
        if let presented = navigationContext?.presentedChild,
           let modalChild = children.first(where: { $0.presentationIdentity === presented }) {
            return modalChild.findTopInternal(visited: visited)
        }

        // 2. Tab-aware.
        if let tab = self as? TabContainerCoordinator,
           let selected = try? tab.selectedChild() {
            return selected.findTopInternal(visited: visited)
        }

        // 3. Last-added child.
        if let last = children.last {
            return last.findTopInternal(visited: visited)
        }

        return self
    }
}
