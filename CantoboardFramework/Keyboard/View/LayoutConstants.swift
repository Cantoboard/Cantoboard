//
//  KeyDimensions.swift
//  Stockboard
//
//  Created by Alex Man on 1/14/21.
//

import Foundation
import UIKit

import CocoaLumberjackSwift

enum PadLayoutIdiom {
    case padShort, padFull4Rows, padFull5Rows
}

enum LayoutIdiom: Equatable {
    case phone, pad(PadLayoutIdiom)
    
    var isPad: Bool {
        switch self {
        case .phone: return false
        case .pad: return true
        }
    }
    
    var isPadFull: Bool {
        switch self {
        case .pad(.padFull4Rows), .pad(.padFull5Rows): return true
        default: return false
        }
    }
}

protocol Copyable {
    init(copyOf: Self)
    func copy() -> Self
}

class PhoneLayoutConstants: LayoutConstants {
    let systemKeyWidthRatio: CGFloat
    let shiftKeyWidthRatio: CGFloat
    
    var letterKeyWidth: CGFloat {
        let keyboardViewLeftRightInset = keyboardViewInsets.left + keyboardViewInsets.right
        return (keyboardWidth - keyboardViewLeftRightInset - 9 * buttonGapX) / 10
    }
    
    var systemKeyWidth: CGFloat {
        return systemKeyWidthRatio * keyboardWidth
    }
    
    var shiftKeyWidth: CGFloat {
        return shiftKeyWidthRatio * keyboardWidth
    }
    
    init(isPortrait: Bool,
         keyboardSize: CGSize,
         buttonGapX: CGFloat,
         systemKeyWidth: CGFloat,
         shiftKeyWidth: CGFloat,
         keyHeight: CGFloat,
         autoCompleteBarHeight: CGFloat,
         keyboardViewLeftRightInset: CGFloat,
         keyboardSuperviewWidth: CGFloat) {
        self.systemKeyWidthRatio = systemKeyWidth / keyboardSize.width
        self.shiftKeyWidthRatio = shiftKeyWidth / keyboardSize.width
        
        super.init(idiom: .phone,
                   isPortrait: isPortrait,
                   keyboardSize: keyboardSize,
                   buttonGapX: buttonGapX,
                   keyHeight: keyHeight,
                   autoCompleteBarHeight: autoCompleteBarHeight,
                   keyViewInsets: isPortrait ? Self.contentEdgeInsetsPhonePortrait : Self.contentEdgeInsetsPhoneLandscape,
                   keyboardViewTopInset: isPortrait ? Self.keyboardViewTopInsetPhonePortrait : Self.keyboardViewTopInsetPhoneLandscape,
                   keyboardViewLeftRightInset: keyboardViewLeftRightInset,
                   keyboardViewBottomInset: isPortrait ? Self.keyboardViewBottomInsetPhonePortrait : Self.keyboardViewBottomInsetPhoneLandscape,
                   keyboardSuperviewWidth: keyboardSuperviewWidth)
    }
    
    required init(copyOf: LayoutConstants) {
        guard let copyOf = copyOf as? Self else {
            fatalError("copyOf source object has incorrect type: \(copyOf.self). Expecting \(Self.self)")
        }
        
        self.systemKeyWidthRatio = copyOf.systemKeyWidthRatio
        self.shiftKeyWidthRatio = copyOf.shiftKeyWidthRatio
        
        super.init(copyOf: copyOf)
    }
}

class PadShortLayoutConstants: LayoutConstants {
    let rightShiftKeyWidth: CGFloat
    let returnKeyWidth: CGFloat
    
    init(isPortrait: Bool,
         keyboardWidth: CGFloat,
         buttonGapX: CGFloat,
         rowGapY: CGFloat,
         returnKeyWidth: CGFloat,
         rightShiftKeyWidth: CGFloat,
         keyHeight: CGFloat,
         autoCompleteBarHeight: CGFloat,
         keyboardViewLeftRightInset: CGFloat,
         keyboardViewBottomInset: CGFloat,
         keyboardSuperviewWidth: CGFloat,
         isAir: Bool = false) {
        self.rightShiftKeyWidth = rightShiftKeyWidth
        self.returnKeyWidth = returnKeyWidth
        
        super.init(idiom: .pad(.padShort),
                   isPortrait: isPortrait,
                   keyboardSize: CGSize(width: keyboardWidth, height: keyHeight * 4 + rowGapY * 3 + autoCompleteBarHeight + Self.keyboardViewTopInsetPad + keyboardViewBottomInset),
                   buttonGapX: buttonGapX,
                   keyHeight: keyHeight,
                   autoCompleteBarHeight: autoCompleteBarHeight,
                   keyViewInsets: isPortrait ? Self.contentEdgeInsetsPadShortAndFullPortrait : Self.contentEdgeInsetsPadShortAndFullLandscape,
                   keyboardViewTopInset: Self.keyboardViewTopInsetPad,
                   keyboardViewLeftRightInset: keyboardViewLeftRightInset,
                   keyboardViewBottomInset: keyboardViewBottomInset,
                   keyboardSuperviewWidth: keyboardSuperviewWidth,
                   isAir: isAir)
    }
    
    required init(copyOf: LayoutConstants) {
        guard let copyOf = copyOf as? Self else {
            fatalError("copyOf source object has incorrect type: \(copyOf.self). Expecting \(Self.self)")
        }
        
        self.rightShiftKeyWidth = copyOf.rightShiftKeyWidth
        self.returnKeyWidth = copyOf.returnKeyWidth
        
        super.init(copyOf: copyOf)
    }
}

class PadFull4RowsLayoutConstants: LayoutConstants {
    let tabDeleteKeyWidth: CGFloat
    
    let capLockKeyWidth: CGFloat
    let leftShiftKeyWidth: CGFloat
    let smallSystemKeyWidth: CGFloat
    
    let returnKeyWidth: CGFloat
    let rightShiftKeyWidth: CGFloat
    let largeSystemKeyWidth: CGFloat
    
    init(isPortrait: Bool,
         keyboardWidth: CGFloat,
         keyboardViewLeftRightInset: CGFloat,
         keyboardViewBottomInset: CGFloat,
         keyboardSuperviewWidth: CGFloat,
         buttonGapX: CGFloat,
         rowGapY: CGFloat,
         autoCompleteBarHeight: CGFloat,
         keyHeight: CGFloat,
         tabDeleteKeyWidth: CGFloat,
         capLockKeyWidth: CGFloat,
         leftShiftKeyWidth: CGFloat,
         smallSystemKeyWidth: CGFloat,
         returnKeyWidth: CGFloat,
         rightShiftKeyWidth: CGFloat,
         largeSystemKeyWidth: CGFloat,
         isAir: Bool = false) {
        self.tabDeleteKeyWidth = tabDeleteKeyWidth
        
        self.capLockKeyWidth = capLockKeyWidth
        self.leftShiftKeyWidth = leftShiftKeyWidth
        self.smallSystemKeyWidth = smallSystemKeyWidth
        
        self.returnKeyWidth = returnKeyWidth
        self.rightShiftKeyWidth = rightShiftKeyWidth
        self.largeSystemKeyWidth = largeSystemKeyWidth

        super.init(idiom: .pad(.padFull4Rows),
                   isPortrait: isPortrait,
                   keyboardSize: CGSize(width: keyboardWidth, height: keyHeight * 4 + rowGapY * 3 + autoCompleteBarHeight + Self.keyboardViewTopInsetPad + keyboardViewBottomInset),
                   buttonGapX: buttonGapX,
                   keyHeight: keyHeight,
                   autoCompleteBarHeight: autoCompleteBarHeight,
                   keyViewInsets: isPortrait ? Self.contentEdgeInsetsPadShortAndFullPortrait : Self.contentEdgeInsetsPadShortAndFullLandscape,
                   keyboardViewTopInset: Self.keyboardViewTopInsetPad,
                   keyboardViewLeftRightInset: keyboardViewLeftRightInset,
                   keyboardViewBottomInset: keyboardViewBottomInset,
                   keyboardSuperviewWidth: keyboardSuperviewWidth,
                   isAir: isAir)
    }
    
    required init(copyOf: LayoutConstants) {
        guard let copyOf = copyOf as? Self else {
            fatalError("copyOf source object has incorrect type: \(copyOf.self). Expecting \(Self.self)")
        }
        
        self.tabDeleteKeyWidth = copyOf.tabDeleteKeyWidth
        
        self.capLockKeyWidth = copyOf.capLockKeyWidth
        self.leftShiftKeyWidth = copyOf.leftShiftKeyWidth
        self.smallSystemKeyWidth = copyOf.smallSystemKeyWidth
        
        self.returnKeyWidth = copyOf.returnKeyWidth
        self.rightShiftKeyWidth = copyOf.rightShiftKeyWidth
        self.largeSystemKeyWidth = copyOf.largeSystemKeyWidth
        
        super.init(copyOf: copyOf)
    }
}

class PadFull5RowsLayoutConstants: LayoutConstants {
    let topRowKeyHeight: CGFloat
    
    let tabKeyWidth: CGFloat
    let capLockKeyWidth: CGFloat
    let leftShiftKeyWidth: CGFloat
    let smallSystemKeyWidth: CGFloat
    
    let deleteKeyWidth: CGFloat
    let returnKeyWidth: CGFloat
    let rightShiftKeyWidth: CGFloat
    let largeSystemKeyWidth: CGFloat
    
    init(isPortrait: Bool,
         keyboardWidth: CGFloat,
         keyboardViewLeftRightInset: CGFloat,
         keyboardViewBottomInset: CGFloat,
         keyboardSuperviewWidth: CGFloat,
         buttonGapX: CGFloat,
         rowGapY: CGFloat,
         autoCompleteBarHeight: CGFloat,
         keyHeight: CGFloat,
         topRowKeyHeight: CGFloat,
         tabKeyWidth: CGFloat,
         capLockKeyWidth: CGFloat,
         leftShiftKeyWidth: CGFloat,
         smallSystemKeyWidth: CGFloat,
         deleteKeyWidth: CGFloat,
         returnKeyWidth: CGFloat,
         rightShiftKeyWidth: CGFloat,
         largeSystemKeyWidth: CGFloat) {
        self.topRowKeyHeight = topRowKeyHeight
        
        self.tabKeyWidth = tabKeyWidth
        self.capLockKeyWidth = capLockKeyWidth
        self.leftShiftKeyWidth = leftShiftKeyWidth
        self.smallSystemKeyWidth = smallSystemKeyWidth
        
        self.deleteKeyWidth = deleteKeyWidth
        self.returnKeyWidth = returnKeyWidth
        self.rightShiftKeyWidth = rightShiftKeyWidth
        self.largeSystemKeyWidth = largeSystemKeyWidth
        
        super.init(
            idiom: .pad(.padFull5Rows),
            isPortrait: isPortrait,
            keyboardSize: CGSize(width: keyboardWidth, height: keyHeight * 4 + topRowKeyHeight + rowGapY * 4 + autoCompleteBarHeight + Self.keyboardViewTopInsetPad + keyboardViewBottomInset),
            buttonGapX: buttonGapX,
            keyHeight: keyHeight,
            autoCompleteBarHeight: autoCompleteBarHeight,
            keyViewInsets: Self.contentEdgeInsetsPad5Rows,
            keyboardViewTopInset: Self.keyboardViewTopInsetPad,
            keyboardViewLeftRightInset: keyboardViewLeftRightInset,
            keyboardViewBottomInset: keyboardViewBottomInset,
            keyboardSuperviewWidth: keyboardSuperviewWidth,
            keyRowGapY: rowGapY)
    }
    
    required init(copyOf: LayoutConstants) {
        guard let copyOf = copyOf as? Self else {
            fatalError("copyOf source object has incorrect type: \(copyOf.self). Expecting \(Self.self)")
        }
        
        self.topRowKeyHeight = copyOf.topRowKeyHeight
        
        self.tabKeyWidth = copyOf.tabKeyWidth
        self.capLockKeyWidth = copyOf.capLockKeyWidth
        self.leftShiftKeyWidth = copyOf.leftShiftKeyWidth
        self.smallSystemKeyWidth = copyOf.smallSystemKeyWidth
        
        self.deleteKeyWidth = copyOf.deleteKeyWidth
        self.returnKeyWidth = copyOf.returnKeyWidth
        self.rightShiftKeyWidth = copyOf.rightShiftKeyWidth
        self.largeSystemKeyWidth = copyOf.largeSystemKeyWidth
        
        super.init(copyOf: copyOf)
    }
}

class LayoutConstants: Copyable {
    // Fixed:
    // Keyboard view padding
    fileprivate static let keyboardViewTopInsetPhonePortrait: CGFloat = 8
    fileprivate static let keyboardViewTopInsetPhoneLandscape: CGFloat = 6
    fileprivate static let keyboardViewTopInsetPad: CGFloat = 8
    fileprivate static let keyboardViewBottomInsetPhonePortrait: CGFloat = 4
    // Below iOS 26, models without home button need smaller inset
    fileprivate static var keyboardViewBottomInsetPhoneLandscape: CGFloat {
        if #available(iOS 26, *) {
            return 4
        } else {
            // Older iOS on devices without home button need smaller inset
            let hasHomeButton = UIScreen.main.bounds.height < 812 // iPhone X and later are taller
            return hasHomeButton ? 4 : 2
        }
    }
    
    // Key view padding
    fileprivate static let contentEdgeInsetsPhonePortrait = UIEdgeInsets(top: 2, left: 1.5, bottom: 2, right: 1.5)
    fileprivate static let contentEdgeInsetsPhoneLandscape = UIEdgeInsets(top: 2, left: 2, bottom: 5, right: 2)
    fileprivate static let contentEdgeInsetsPadShortAndFullPortrait = UIEdgeInsets(top: 6, left: 6, bottom: 6, right: 6)
    fileprivate static let contentEdgeInsetsPadShortAndFullLandscape = UIEdgeInsets(top: 9, left: 9, bottom: 9, right: 9)
    fileprivate static let contentEdgeInsetsPad5Rows = UIEdgeInsets(top: 10, left: 13, bottom: 10, right: 13)
    
    // Border radius from status button, popup view, etc.
    public static let commonViewCornerRadius: CGFloat = Settings.cached.shouldUseLiquidGlassTheme ? 8 : 5
    
    // Provided:
    // Keyboard size
    let idiom: LayoutIdiom
    let isPortrait: Bool
    let keyboardHeight: CGFloat
    let keyboardViewInsets: UIEdgeInsets
    
    // General
    let keyHeight: CGFloat
    let autoCompleteBarHeight: CGFloat
    let keyViewInsets: UIEdgeInsets
    let statusMenuWidth: CGFloat
    let statusMenuItemHeight: CGFloat
    
    // Downcast helpers
    var asPhoneLayoutConstants: PhoneLayoutConstants? {
        return self as? PhoneLayoutConstants
    }
    
    var asPadShortLayoutConstants: PadShortLayoutConstants? {
        return self as? PadShortLayoutConstants
    }
    
    var asPadFull4RowsLayoutConstants: PadFull4RowsLayoutConstants? {
        return self as? PadFull4RowsLayoutConstants
    }
    
    var asPadFull5RowsLayoutConstants: PadFull5RowsLayoutConstants? {
        return self as? PadFull5RowsLayoutConstants
    }

    // Computed:
    let keyboardViewHeight: CGFloat
    
    let buttonGapX: CGFloat
    let keyRowGapY: CGFloat
    
    let keypadButtonUnitSize: CGSize
    
    var keyboardWidth: CGFloat
    var keyboardSize: CGSize {
        get {
            return CGSize(width: keyboardWidth, height: keyboardHeight)
        }
    }
    
    let candidatePaneViewLeftRightInset: CGFloat
    let compositionViewHeight: CGFloat
    let filterBarViewHeight: CGFloat
    
    var numOfSingleCharCandidateInRow: Double {
        switch idiom {
        case .phone:
            return isPortrait ? 7.75 : 15
        case .pad:
            return isPortrait ? 16 : 22
        }
    }
    
    var keyShadowHeight: CGFloat {
        Settings.cached.shouldUseLiquidGlassTheme ? 0 : 1
    }
    
    var cornerRadius: CGFloat {
        (idiom.isPad && !isPortrait ? 8 : 5) * (Settings.cached.shouldUseLiquidGlassTheme ? 1.5 : 1)
    }
    
    internal init(idiom: LayoutIdiom,
                  isPortrait: Bool,
                  keyboardSize: CGSize,
                  buttonGapX: CGFloat,
                  keyHeight: CGFloat,
                  autoCompleteBarHeight: CGFloat,
                  keyViewInsets: UIEdgeInsets,
                  keyboardViewTopInset: CGFloat,
                  keyboardViewLeftRightInset: CGFloat,
                  keyboardViewBottomInset: CGFloat,
                  keyboardSuperviewWidth: CGFloat,
                  keyRowGapY: CGFloat? = nil,
                  isAir: Bool = false,
                  phoneLayoutConstants: PhoneLayoutConstants? = nil,
                  padShortLayoutConstants: PadShortLayoutConstants? = nil,
                  padFull4RowsLayoutConstants: PadFull4RowsLayoutConstants? = nil,
                  padFull5RowsLayoutConstants: PadFull5RowsLayoutConstants? = nil) {
        self.idiom = idiom
        self.isPortrait = isPortrait
        self.keyboardWidth = keyboardSize.width
        self.keyboardHeight = keyboardSize.height
        self.buttonGapX = buttonGapX
        self.keyboardViewInsets = UIEdgeInsets(top: keyboardViewTopInset, left: keyboardViewLeftRightInset, bottom: keyboardViewBottomInset, right: keyboardViewLeftRightInset)
        self.keyHeight = keyHeight
        self.autoCompleteBarHeight = autoCompleteBarHeight
        self.keyViewInsets = keyViewInsets
        let keyboardViewHeight = keyboardSize.height - autoCompleteBarHeight - keyboardViewTopInset - keyboardViewBottomInset
        self.keyboardViewHeight = keyboardViewHeight
        self.keyRowGapY = keyRowGapY ?? (keyboardViewHeight - 4 * keyHeight) / 3
        
        let width = (keyboardSize.width - 2 * keyboardViewLeftRightInset - 4 * buttonGapX) / 5
        let height = ((keyboardSize.height - keyboardViewTopInset - keyboardViewBottomInset - autoCompleteBarHeight) - 3 * buttonGapX) / 4
        keypadButtonUnitSize = CGSize(width: width, height: height)
        
        switch idiom {
        case .phone:
            candidatePaneViewLeftRightInset = 0
        case .pad(.padFull5Rows):
            candidatePaneViewLeftRightInset = isPortrait ? 284 : 353
        case .pad(.padShort) where !isAir, .pad(.padFull4Rows) where isAir:
            candidatePaneViewLeftRightInset = isPortrait ? 153 : 179
        default:
            candidatePaneViewLeftRightInset = isPortrait ? 186 : 223
        }
        compositionViewHeight = idiom == .phone ? 24 : 28
        filterBarViewHeight = 32
        statusMenuWidth = 3 / 7 * keyboardSize.width
        statusMenuItemHeight = keyboardSize.height / (idiom == .phone && !isPortrait ? 3.5 : 5)
    }
    
    required init(copyOf: LayoutConstants) {
        self.idiom = copyOf.idiom
        self.isPortrait = copyOf.isPortrait
        self.keyboardWidth = copyOf.keyboardWidth
        self.keyboardHeight = copyOf.keyboardHeight
        self.keyboardViewInsets = copyOf.keyboardViewInsets
        self.keyHeight = copyOf.keyHeight
        self.autoCompleteBarHeight = copyOf.autoCompleteBarHeight
        self.keyViewInsets = copyOf.keyViewInsets
        self.keyboardViewHeight = copyOf.keyboardViewHeight
        self.buttonGapX = copyOf.buttonGapX
        self.keyRowGapY = copyOf.keyRowGapY
        self.keypadButtonUnitSize = copyOf.keypadButtonUnitSize
        self.candidatePaneViewLeftRightInset = copyOf.candidatePaneViewLeftRightInset
        self.compositionViewHeight = copyOf.compositionViewHeight
        self.statusMenuWidth = copyOf.statusMenuWidth
        self.statusMenuItemHeight = copyOf.statusMenuItemHeight
        self.filterBarViewHeight = copyOf.filterBarViewHeight
    }
    
    func copy() -> Self {
        if type(of: Self.self) == LayoutConstants.Type.self {
            fatalError("LayoutConstants is an abstract class and should not be copied.")
        }
        return Self.init(copyOf: self)
    }
}

let layoutConstantsList: [IntDuplet: LayoutConstants] = [
    // iPhone 17 Air
    // Portrait:
    IntDuplet(420, 912): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 420, height: 226+45),
        buttonGapX: 6,
        systemKeyWidth: 46,
        shiftKeyWidth: 48,
        keyHeight: 45,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 4,
        keyboardSuperviewWidth: 420),
    // Landscape:
    IntDuplet(912, 420): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 678, height: 143+38),
        buttonGapX: 6,
        systemKeyWidth: 62,
        shiftKeyWidth: 82,
        keyHeight: 27,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 4,
        keyboardSuperviewWidth: 912),
    
    // iPhone 17 Pro Max, 16 Pro Max
    // Portrait:
    IntDuplet(440, 956): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 440, height: 226+45),
        buttonGapX: 6,
        systemKeyWidth: 50,
        shiftKeyWidth: 48,
        keyHeight: 45,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 4,
        keyboardSuperviewWidth: 440),
    // Landscape:
    IntDuplet(956, 440): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 722, height: 160+38),
        buttonGapX: 5,
        systemKeyWidth: 65,
        shiftKeyWidth: 88,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 956),
    
    // iPhone 17, 17 Pro, 16 Pro
    // Portrait:
    IntDuplet(402, 874): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 402, height: 216+45),
        buttonGapX: 6,
        systemKeyWidth: 44,
        shiftKeyWidth: 45,
        keyHeight: 42,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 402),
    // Landscape:
    IntDuplet(874, 402): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 723, height: 160+38),
        buttonGapX: 5,
        systemKeyWidth: 65,
        shiftKeyWidth: 88,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 874),
    
    // iPhone 16 Plus, 15 Plus, 15 Pro Max, 14 Pro Max
    // Portrait:
    IntDuplet(430, 932): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 430, height: 226+45),
        buttonGapX: 6,
        systemKeyWidth: 48,
        shiftKeyWidth: 47,
        keyHeight: 45,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 4,
        keyboardSuperviewWidth: 430),
    // Landscape:
    IntDuplet(932, 430): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 697, height: 160+38),
        buttonGapX: 5,
        systemKeyWidth: 62,
        shiftKeyWidth: 84,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 932),
    
    // iPhone 16, 15, 15 Pro, 14 Pro
    // Portrait:
    IntDuplet(393, 852): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 393, height: 216+45),
        buttonGapX: 6,
        systemKeyWidth: 43,
        shiftKeyWidth: 44,
        keyHeight: 42,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 393),
    // Landscape:
    IntDuplet(852, 393): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 702, height: 160+38),
        buttonGapX: 5,
        systemKeyWidth: 63,
        shiftKeyWidth: 85,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 852),
    
    // iPhone 14 Plus, 13 Pro Max, 12 Pro Max
    // Portrait:
    IntDuplet(428, 926): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 428, height: 226+45),
        buttonGapX: 6,
        systemKeyWidth: 48,
        shiftKeyWidth: 47,
        keyHeight: 45,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 4,
        keyboardSuperviewWidth: 428),
    // Landscape:
    IntDuplet(926, 428): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 692, height: 160+38),
        buttonGapX: 5,
        systemKeyWidth: 62,
        shiftKeyWidth: 84,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 926),
    
    // iPhone 17e, 16e, 14, 13, 13 Pro, 12, 12 Pro
    // Portrait:
    IntDuplet(390, 844): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 390, height: 216+45),
        buttonGapX: 6,
        systemKeyWidth: 43,
        shiftKeyWidth: 44,
        keyHeight: 42,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 390),
    // Landscape:
    IntDuplet(844, 390): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 694, height: 160+38),
        buttonGapX: 5,
        systemKeyWidth: 62,
        shiftKeyWidth: 84,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 844),
    
    // iPhone 13 mini, 12 mini, 11 Pro, XS, X
    // Portrait:
    IntDuplet(375, 812): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 375, height: 216+45),
        buttonGapX: 6,
        systemKeyWidth: 40,
        shiftKeyWidth: 42,
        keyHeight: 42,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 375),
    // Landscape:
    IntDuplet(812, 375): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 662, height: 150+38),
        buttonGapX: 5,
        systemKeyWidth: 59,
        shiftKeyWidth: 80,
        keyHeight: 30,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 812),
    
    // iPhone 11 Pro Max, 11, XR, XS Max
    // Portrait:
    IntDuplet(414, 896): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 414, height: 226+45),
        buttonGapX: 6,
        systemKeyWidth: 46,
        shiftKeyWidth: 46,
        keyHeight: 45,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 4,
        keyboardSuperviewWidth: 414),
    // Landscape:
    IntDuplet(896, 414): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 662, height: 150+38),
        buttonGapX: 5,
        systemKeyWidth: 59,
        shiftKeyWidth: 80,
        keyHeight: 30,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 896),
    
    // iPhone 8 Plus, 7 Plus, 6s Plus, 6 Plus
    // Portrait:
    IntDuplet(414, 736): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 414, height: 226+45),
        buttonGapX: 6,
        systemKeyWidth: 46,
        shiftKeyWidth: 45,
        keyHeight: 45,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 4,
        keyboardSuperviewWidth: 414),
    // Landscape:
    IntDuplet(736, 414): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 588, height: 162+38),
        buttonGapX: 6,
        systemKeyWidth: 69,
        shiftKeyWidth: 69,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 2,
        keyboardSuperviewWidth: 736),
    
    // iPhone SE (2nd-3rd gen), 8, 7, 6s, 6
    // Portrait:
    IntDuplet(375, 667): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 375, height: 216+45),
        buttonGapX: 6,
        systemKeyWidth: 40,
        shiftKeyWidth: 42,
        keyHeight: 42,
        autoCompleteBarHeight: 45,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 375),
    // Landscape:
    IntDuplet(667, 375): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 526, height: 162+38),
        buttonGapX: 6,
        systemKeyWidth: 63,
        shiftKeyWidth: 63,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 667),
    
    // iPhone SE (1st gen), 5c, 5s, 5, iPod touch (5-7th gen)
    // Portrait:
    IntDuplet(320, 568): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 320, height: 216+38),
        buttonGapX: 6,
        systemKeyWidth: 34,
        shiftKeyWidth: 36,
        keyHeight: 38,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 320),
    // Landscape:
    IntDuplet(568, 320): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 568, height: 162+38),
        buttonGapX: 5,
        systemKeyWidth: 50,
        shiftKeyWidth: 68,
        keyHeight: 32,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 568),
    
    // iPhone zoomed view
    // Portrait:
    IntDuplet(320, 693): PhoneLayoutConstants(
        isPortrait: true,
        keyboardSize: CGSize(width: 320, height: 206+38),
        buttonGapX: 6,
        systemKeyWidth: 34,
        shiftKeyWidth: 35,
        keyHeight: 40,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 320),
    // Landscape:
    // TODO fine tune these constants to better match system keyboard.
    IntDuplet(693, 320): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 543, height: 147+38),
        buttonGapX: 5,
        systemKeyWidth: 50,
        shiftKeyWidth: 68,
        keyHeight: 29,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 543),
    
    // iPad Pro (7-8th gen 13")
    // Portrait:
    IntDuplet(1032, 1376): PadFull5RowsLayoutConstants(
        isPortrait: true,
        keyboardWidth: 1032,
        keyboardViewLeftRightInset: 4,
        keyboardViewBottomInset: 4,
        keyboardSuperviewWidth: 1032,
        buttonGapX: 7,
        rowGapY: 7,
        autoCompleteBarHeight: 55,
        keyHeight: 61.5,
        topRowKeyHeight: 46.5,
        tabKeyWidth: 107,
        capLockKeyWidth: 120.5,
        leftShiftKeyWidth: 155,
        smallSystemKeyWidth: 94,
        deleteKeyWidth: 107,
        returnKeyWidth: 120.5,
        rightShiftKeyWidth: 156.5,
        largeSystemKeyWidth: 144),
    // Landscape:
    IntDuplet(1376, 1032): PadFull5RowsLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1376,
        keyboardViewLeftRightInset: 4.5,
        keyboardViewBottomInset: 4,
        keyboardSuperviewWidth: 1376,
        buttonGapX: 9,
        rowGapY: 8.5,
        autoCompleteBarHeight: 55,
        keyHeight: 80,
        topRowKeyHeight: 59.5,
        tabKeyWidth: 136,
        capLockKeyWidth: 158.5,
        leftShiftKeyWidth: 205.5,
        smallSystemKeyWidth: 126,
        deleteKeyWidth: 136,
        returnKeyWidth: 158,
        rightShiftKeyWidth: 205.5,
        largeSystemKeyWidth: 193),
    
    // iPad Pro (7-8th gen 11")
    // Portrait:
    IntDuplet(834, 1210): PadFull4RowsLayoutConstants(
        isPortrait: true,
        keyboardWidth: 834,
        keyboardViewLeftRightInset: 10,
        keyboardViewBottomInset: 8,
        keyboardSuperviewWidth: 834,
        buttonGapX: 10,
        rowGapY: 9,
        autoCompleteBarHeight: 55,
        keyHeight: 55,
        tabDeleteKeyWidth: 59.5,
        capLockKeyWidth: 87,
        leftShiftKeyWidth: 112.5,
        smallSystemKeyWidth: 59.5,
        returnKeyWidth: 106,
        rightShiftKeyWidth: 89.5,
        largeSystemKeyWidth: 94),
    // Landscape:
    IntDuplet(1210, 834): PadFull4RowsLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1210,
        keyboardViewLeftRightInset: 14,
        keyboardViewBottomInset: 10,
        keyboardSuperviewWidth: 1210,
        buttonGapX: 14,
        rowGapY: 12,
        autoCompleteBarHeight: 55,
        keyHeight: 74,
        tabDeleteKeyWidth: 104,
        capLockKeyWidth: 137.5,
        leftShiftKeyWidth: 181,
        smallSystemKeyWidth: 84,
        returnKeyWidth: 167,
        rightShiftKeyWidth: 124,
        largeSystemKeyWidth: 121.5),
    
    // iPad Air (6-8th gen 13"), Pro (1st-6th gen 12.9")
    // Portrait:
    IntDuplet(1024, 1366): PadFull5RowsLayoutConstants(
        isPortrait: true,
        keyboardWidth: 1024,
        keyboardViewLeftRightInset: 4,
        keyboardViewBottomInset: 4,
        keyboardSuperviewWidth: 1024,
        buttonGapX: 7,
        rowGapY: 7,
        autoCompleteBarHeight: 55,
        keyHeight: 61,
        topRowKeyHeight: 46,
        tabKeyWidth: 106,
        capLockKeyWidth: 119,
        leftShiftKeyWidth: 154,
        smallSystemKeyWidth: 93,
        deleteKeyWidth: 106,
        returnKeyWidth: 120,
        rightShiftKeyWidth: 155,
        largeSystemKeyWidth: 143),
    // Landscape:
    IntDuplet(1366, 1024): PadFull5RowsLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1366,
        keyboardViewLeftRightInset: 4.5,
        keyboardViewBottomInset: 4,
        keyboardSuperviewWidth: 1366,
        buttonGapX: 9,
        rowGapY: 9,
        autoCompleteBarHeight: 55,
        keyHeight: 79,
        topRowKeyHeight: 59,
        tabKeyWidth: 135,
        capLockKeyWidth: 157,
        leftShiftKeyWidth: 204,
        smallSystemKeyWidth: 125,
        deleteKeyWidth: 135,
        returnKeyWidth: 157,
        rightShiftKeyWidth: 204,
        largeSystemKeyWidth: 192),
    
    // iPad Pro (3rd-6th gen 11")
    // Portrait:
    IntDuplet(834, 1194): PadFull4RowsLayoutConstants(
        isPortrait: true,
        keyboardWidth: 834,
        keyboardViewLeftRightInset: 10,
        keyboardViewBottomInset: 8,
        keyboardSuperviewWidth: 834,
        buttonGapX: 10,
        rowGapY: 9,
        autoCompleteBarHeight: 55,
        keyHeight: 55,
        tabDeleteKeyWidth: 59.5,
        capLockKeyWidth: 87,
        leftShiftKeyWidth: 112.5,
        smallSystemKeyWidth: 59.5,
        returnKeyWidth: 106,
        rightShiftKeyWidth: 89.5,
        largeSystemKeyWidth: 94),
    // Landscape:
    IntDuplet(1194, 834): PadFull4RowsLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1194,
        keyboardViewLeftRightInset: 14,
        keyboardViewBottomInset: 10,
        keyboardSuperviewWidth: 1180,
        buttonGapX: 14,
        rowGapY: 12,
        autoCompleteBarHeight: 55,
        keyHeight: 74,
        tabDeleteKeyWidth: 103,
        capLockKeyWidth: 136,
        leftShiftKeyWidth: 179,
        smallSystemKeyWidth: 82.5,
        returnKeyWidth: 164.5,
        rightShiftKeyWidth: 121.5,
        largeSystemKeyWidth: 121.5),
    
    // iPad Air (4-5th gen 10.9", 6-8th gen 11"), iPad (10th gen 10.9", 11th gen 11")
    // Portrait:
    IntDuplet(820, 1180): PadFull4RowsLayoutConstants(
        isPortrait: true,
        keyboardWidth: 820,
        keyboardViewLeftRightInset: 10,
        keyboardViewBottomInset: 8,
        keyboardSuperviewWidth: 820,
        buttonGapX: 10,
        rowGapY: 9,
        autoCompleteBarHeight: 55,
        keyHeight: 54.5,
        tabDeleteKeyWidth: 58,
        capLockKeyWidth: 85,
        leftShiftKeyWidth: 110.5,
        smallSystemKeyWidth: 58.5,
        returnKeyWidth: 102,
        rightShiftKeyWidth: 86,
        largeSystemKeyWidth: 94,
        isAir: true),
    // Landscape:
    IntDuplet(1180, 820): PadFull4RowsLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1180,
        keyboardViewLeftRightInset: 14,
        keyboardViewBottomInset: 10,
        keyboardSuperviewWidth: 1180,
        buttonGapX: 14,
        rowGapY: 12,
        autoCompleteBarHeight: 55,
        keyHeight: 72.5,
        tabDeleteKeyWidth: 101,
        capLockKeyWidth: 134,
        leftShiftKeyWidth: 176.5,
        smallSystemKeyWidth: 81.5,
        returnKeyWidth: 161.5,
        rightShiftKeyWidth: 120,
        largeSystemKeyWidth: 121.5,
        isAir: true),
    
    // iPad (7-9th gen 10.2")
    // Portrait:
    IntDuplet(810, 1080): PadShortLayoutConstants(
        isPortrait: true,
        keyboardWidth: 810,
        buttonGapX: 12,
        rowGapY: 9,
        returnKeyWidth: 112.5,
        rightShiftKeyWidth: 81,
        keyHeight: 55,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 6,
        keyboardViewBottomInset: 8,
        keyboardSuperviewWidth: 810),
    // Landscape:
    IntDuplet(1080, 810): PadShortLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1080,
        buttonGapX: 14.5,
        rowGapY: 12,
        returnKeyWidth: 152,
        rightShiftKeyWidth: 111.5,
        keyHeight: 74,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 7,
        keyboardViewBottomInset: 10,
        keyboardSuperviewWidth: 1080),
    
    // iPad mini (6-7th gen 8.3")
    // Portrait:
    IntDuplet(744, 1133): PadShortLayoutConstants(
        isPortrait: true,
        keyboardWidth: 744,
        buttonGapX: 12,
        rowGapY: 8,
        returnKeyWidth: 102.5,
        rightShiftKeyWidth: 73.5,
        keyHeight: 55,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 6,
        keyboardViewBottomInset: 8,
        keyboardSuperviewWidth: 744),
    // Landscape:
    IntDuplet(1133, 744): PadShortLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1133,
        buttonGapX: 14.5,
        rowGapY: 11,
        returnKeyWidth: 160,
        rightShiftKeyWidth: 116.5,
        keyHeight: 75,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 7,
        keyboardViewBottomInset: 10,
        keyboardSuperviewWidth: 1133),
    
    // iPad Air (3rd gen 10.5"), iPad Pro (2nd gen 10.5")
    // Portrait:
    IntDuplet(834, 1112): PadShortLayoutConstants(
        isPortrait: true,
        keyboardWidth: 834,
        buttonGapX: 12,
        rowGapY: 9,
        returnKeyWidth: 115.5,
        rightShiftKeyWidth: 83,
        keyHeight: 55,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 6.5,
        keyboardViewBottomInset: 8,
        keyboardSuperviewWidth: 834,
        isAir: true),
    // Landscape:
    IntDuplet(1112, 834): PadShortLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1112,
        buttonGapX: 14.5,
        rowGapY: 12,
        returnKeyWidth: 156.5,
        rightShiftKeyWidth: 114.5,
        keyHeight: 74,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 7.5,
        keyboardViewBottomInset: 10,
        keyboardSuperviewWidth: 1112,
        isAir: true),
    
    // iPad (1st-6th gen 9.7"), iPad Pro (1st gen 9.7"), iPad Air (1st-2nd gen 9.7"), iPad mini (1st-5th gen 7.9")
    // Portrait:
    IntDuplet(768, 1024): PadShortLayoutConstants(
        isPortrait: true,
        keyboardWidth: 768,
        buttonGapX: 12,
        rowGapY: 9,
        returnKeyWidth: 106,
        rightShiftKeyWidth: 76,
        keyHeight: 55,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 6,
        keyboardViewBottomInset: 8,
        keyboardSuperviewWidth: 768),
    // Landscape:
    IntDuplet(1024, 768): PadShortLayoutConstants(
        isPortrait: false,
        keyboardWidth: 1024,
        buttonGapX: 12,
        rowGapY: 9,
        returnKeyWidth: 144,
        rightShiftKeyWidth: 105,
        keyHeight: 74,
        autoCompleteBarHeight: 55,
        keyboardViewLeftRightInset: 7,
        keyboardViewBottomInset: 10,
        keyboardSuperviewWidth: 1024),
    
    // iPad floating mode
    IntDuplet(320, 254): PhoneLayoutConstants(
        isPortrait: false,
        keyboardSize: CGSize(width: 320, height: 254),
        buttonGapX: 6,
        systemKeyWidth: 34,
        shiftKeyWidth: 36,
        keyHeight: 39,
        autoCompleteBarHeight: 38,
        keyboardViewLeftRightInset: 3,
        keyboardSuperviewWidth: 320),
]

extension LayoutConstants {
    static var forMainScreen: LayoutConstants {
        return getContants(screenSize: UIScreen.main.bounds.size)
    }
    
    static func getContants(screenSize: CGSize) -> LayoutConstants {
        guard let ret = layoutConstantsList[IntDuplet(Int(screenSize.width), Int(screenSize.height))] else {
            DDLogInfo("Cannot find constants for (\(screenSize.width), \(screenSize.height)).")
            
            var currentBestMatchResolution: IntDuplet? = nil
            for resolution in layoutConstantsList.keys {
                if CGFloat(resolution.a) <= screenSize.width && resolution.a > (currentBestMatchResolution?.a ?? -1) {
                    currentBestMatchResolution = resolution
                }
            }
            
            guard let currentBestMatchResolution,
                  let bestMatch = layoutConstantsList[currentBestMatchResolution] else {
                let errorMessage = "Unsupported screen size: \(screenSize)."
                DDLogError(errorMessage)
                fatalError(errorMessage)
            }
            
            DDLogInfo("Best matching screen size for \(screenSize) is \(currentBestMatchResolution).")
            return bestMatch.copy()
        }
        
        return ret.copy()
    }
    
    func getButtonFontSize(_ keyCap: KeyCap) -> CGFloat {
        switch keyCap {
        case .returnKey(.emergencyCall) where idiom == .phone: return 12
        case .keyboardType(.symbolic) where idiom == .phone, .keyboardType(.alphabetic) where idiom == .phone: return 14
        case .keyboardType(.numeric) where idiom == .pad(.padShort), .keyboardType(.alphabetic) where idiom == .pad(.padShort): return 20
        case .keyboardType(.emojis): return 22
        case .character(".com", _, _),
             .jyutPing10Keys,
             .keyboardType,
             .returnKey where idiom == .phone, .returnKey(.confirm),
             .rime,
             .space,
             .toggleInputMode,
             "^_^",
             .keypadRimeDelimiter,
             .selectRomanization: return 16
        case .returnKey, "\t", .shift, .nextKeyboard, .dismissKeyboard: return 18
        case .combo: return 18
        case .cangjie(_, _, _, .cangjieRoot): return 20
        case .backspace: return 20
        case .currency where idiom.isPad: return 20
        case .character(let c, _, _), .contextual(.character(let c)):
            if let firstCharacter = c.first, firstCharacter.isEnglishLetter { return firstCharacter.isUppercase ? 22 : 23 }
            
            if idiom == .pad(.padFull5Rows) && "[]/\\".contains(c) {
                return 19
            } else if idiom.isPad && idiom != .pad(.padFull5Rows) && "@#/()（）「」’%-~…､;:／—～⋯、；：，。".contains(c) {
                return 20
            }
        default: ()
        }
        return idiom == .phone ? 22 : 24
    }
}
