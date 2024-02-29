//
//  DeviceMetrics.swift
//  PlaiList
//
//  Created by Bekir AKIN on 23.02.2024.
//

import UIKit
class DeviceMetrics {

    let screenSize: CGSize

    init() {
        screenSize = UIScreen.main.bounds.size
    }

    var horizontalPadding: CGFloat {
        16
    }
}
