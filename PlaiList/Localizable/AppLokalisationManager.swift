//
//  AppLokalisationManager.swift
//  Aura
//
//  Created by Bekir Onat AKIN on 10.06.2021.
//  Copyright © 2021 Broadmind. All rights reserved.
//

import Foundation

class AppLocalisation {
    
    static var language: String {
        get {
            let lang = UserDefaults.standard.string(forKey: "app_language") ?? "en"
            return lang
        }
        set{
            UserDefaults.standard.set(newValue, forKey: "app_language")
            UserDefaults.standard.synchronize()
        }
    }
    
    static var choose_language: String { "choose_language".localized }
    static var close: String { "close".localized }
    static var coming_soon: String { "coming_soon".localized }
    static var spotlight: String {  "spotlight".localized }
    static var museum_discover_info: String {  "museum_discover_info".localized }
    static var permission_notification_title: String {  "permission_notification_title".localized }
    static var permission_notification_desc: String {  "permission_notification_desc".localized }
    static var downloads: String { "downloads".localized }
    static var home: String { "home".localized }
    static var history: String { "history".localized }
    static var settings: String { "settings".localized }
    static var help: String { "help".localized }
    
    static var legal: String { "legal".localized }
    static var my_account: String { "my_account".localized }
    static var sign_in: String { "sign_in".localized }
    static var create_account: String { "create_account".localized }
    static var trending: String { "trending".localized }
    static var try_text: String { "try".localized }
    static var try_format: String { "try_format".localized }
    static var try_museum: String { "try_museum".localized }
    static var found_in_exhibits: String { "found_in_exhibits".localized }
    static var found_in_tours: String { "found_in_tours".localized }
    static var found_in_chapters: String { "found_in_chapters".localized }
    static var search: String { "search".localized }
    static var sorry: String { "sorry".localized }
    static var back: String { "back".localized }
    static var no_exhibit_message: String  { "no_exhibit_message".localized }
    
    static var no_map_message: String { "no_map_message".localized }
    static var aura_maps: String { "aura_maps".localized }
    static var explore_the_museum: String { "explore_the_museum".localized }
    
    static var see_all_essentials: String { "see_all_essentials".localized }
    static var see_all_themes: String { "see_all_themes".localized }
    static var exhibits_count: String { "exhibits_count".localized }
    
    static var no_floor_plan_message: String { "no_floor_plan_message".localized }
    static var see_all_count: String {"see_all_count".localized }
    static var see_all: String { "see_all".localized }
    static var check_out_aura: String  { "check_out_aura".localized }
    
    static var report: String { "report".localized }
    static var share: String { "share".localized }
    static var cancel: String { "cancel".localized }
    static var by_aura_originals: String { "by_aura_originals".localized }
    static var tracks_count: String { "tracks_count".localized }
    static var must_see: String { "must_see".localized }
    static var filter_count: String { "filter_count".localized }
    static var filter: String { "filter".localized }
    
    static var download: String { "download".localized }
    static var downloaded: String { "downloaded".localized }
    static var tracks_count_info: String { "tracks_count_info".localized }
    static var newline_by: String { "newline_by".localized }
    static var by: String { "by".localized }
    static var cant_find_exhibit: String { "cant_find_exhibit".localized }
    
    static var hear_others_say: String { "hear_others_say".localized }
    static var less: String { "less".localized }
    static var more: String { "more".localized }
    
    static var listen: String { "listen".localized }
    static var dismiss: String { "dismiss".localized }
    static var is_nearby: String { "is_nearby".localized }
    
    static var apply: String { "apply".localized }
    static var reset_filter: String { "reset_filter".localized }
    static var filter_exhibits: String { "filter_exhibits".localized }
    
    static var welcome_to: String { "welcome_to".localized }
    static var beacon_part_1: String { "beacon_part_1".localized }
    static var beacon_part_2: String { "beacon_part_2".localized }
    static var bluetooth_beacon: String { "bluetooth_beacon".localized }
    static var membership_boarding: String { "membership_boarding".localized }
    
    static var acceptable_use_policy: String { "acceptable_use_policy".localized }
    static var terms_and_conditions: String { "terms_and_conditions".localized }
    static var privacy_policy: String { "privacy_policy".localized }
    static var privacy_notice: String { "privacy_notice".localized }
    
    static var and: String { "and".localized }
    static var you_can_read: String {"you_can_read".localized }
    static var credits: String { "credits".localized }
    static var sign_up_we_will_let_you_know: String { "sign_up_we_will_let_you_know".localized }
    static var we_will_let_you_know: String { "we_will_let_you_know".localized }
    
    static var sign_up: String { "sign_up".localized }
    static var membership_intro_desc: String { "membership_intro_desc".localized }
    static var membership_intro_title: String { "membership_intro_title".localized }
    static var no_tours_downloaded: String { "no_tours_downloaded".localized }
    static var onboarding_text: String { "onboarding_text".localized }
    static var start_discovering: String { "start_discovering".localized }
    static var phone_offline: String { "phone_offline".localized }
    
    static var discover: String { "discover".localized }
    static var discover_subtitle: String { "discover_subtitle".localized }
    static var search_no_result: String { "search_no_result".localized }
    static var keypad_description: String { "keypad_description".localized }
    static var find_an_exhibit: String { "find_an_exhibit".localized }
    static var floor_plan: String { "floor_plan".localized }
    static var bluetooth_beacon_below_text: String { "bluetooth_beacon_below_text".localized }
    static var continue_text: String { "continue_text".localized }
    static var keypad: String { "keypad".localized }
    
    static var about_this_tour: String { "about_this_tour".localized }
    static var start_tour: String { "start_tour".localized }
    static var information: String { "information".localized }
    static var publisher: String { "publisher".localized }
    static var playtime: String { "playtime".localized }
    static var length: String { "length".localized }
    static var language_text: String { "language".localized }
    static var tour_details: String { "tour_details".localized }
    static var use_offline: String { "use_offline".localized }
    static var use_offline_desc: String { "use_offline_desc".localized }
    
    static var floor: String { "floor".localized }
    static var room: String { "room".localized }
    static var collection: String { "collection".localized }
    static var location: String { "location".localized }
    static var cant_find: String { "cant_find".localized }
    static var show_on_map: String { "show_on_map".localized }
    static var locate_on_map: String { "locate_on_map".localized }
    static var transcript: String { "transcript".localized }
    static var dontAsk: String { "dont_ask".localized }
    static var enable: String { "enable".localized }

}

public extension String {

    var localized: String {
        let language = AppLocalisation.language
        guard let path = Bundle.main.path(forResource: language, ofType: "lproj"), let bundle = Bundle(path: path) else{
            return NSLocalizedString(self,comment: "")
        }
        return NSLocalizedString(self, tableName: nil, bundle: bundle, value: "", comment: "")
    }
    
    func with(_ args: CVarArg?...) -> String {
        let mapped = args.compactMap({ $0 })
        return String(format: self, arguments: mapped)
    }
    
    var languageName: String? {
        let locale = Locale(identifier: self)
        return locale.localizedString(forLanguageCode: self)?.capitalized
    }
}
