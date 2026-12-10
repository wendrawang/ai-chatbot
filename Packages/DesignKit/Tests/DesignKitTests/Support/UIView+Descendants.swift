//
//  UIView+Descendants.swift
//  DesignKitTests
//
//  Created by Wendra on 4/12/26.
//

import UIKit

extension UIView {
    /// Semua turunan view ini (tidak termasuk view ini sendiri) yang bertipe `type`.
    func descendants<Descendant: UIView>(of type: Descendant.Type) -> [Descendant] {
        subviews.flatMap { subview in
            let own = (subview as? Descendant).map { [$0] } ?? []
            return own + subview.descendants(of: type)
        }
    }
}
