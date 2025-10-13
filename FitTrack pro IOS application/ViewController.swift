//
//  ViewController.swift
//  FitTrack pro IOS application
//
//  Created by Serg on 13/10/2025.
//

import UIKit
import Firebase


class ViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let db = Firestore.firestore()
        
        db.collection("wine").addDocument(data: ["year":2017, "type": "cab", "label": "Stoney Path"])
    }
}
