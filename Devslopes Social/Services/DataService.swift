//
//  DataService.swift
//  Devslopes Social
//
//  Created by Omishe Hernandez on 31/05/26.
//

import Firebase
import FirebaseStorage
import SwiftKeychainWrapper

let DB_BASE = Database.database().reference()
let STORAGE_BASE = Storage.storage().reference()

class DataService {
    
    static let ds = DataService()
    
    private var _REF_BASE = DB_BASE
    private var _REF_POSTS = DB_BASE.child("posts")
    private var _REF_USERS = DB_BASE.child("users")
    private var _REF_POST_IMAGES = STORAGE_BASE.child("post-pics")
    
    var REF_BASE: DatabaseReference {
        return _REF_BASE
    }
    
    var REF_POSTS: DatabaseReference {
        return _REF_POSTS
    }
    
    var REF_USERS: DatabaseReference {
        return  _REF_USERS
    }
    
    var REF_USER_CURRENT: DatabaseReference {
        
        let uuid = KeychainWrapper.standard.string(forKey: KEY_ID)
        let user = REF_USERS.child(uuid!)
        return user
    }
    
    var REF_POST_IMAGES: StorageReference {
        return _REF_POST_IMAGES
    }
    
    func createFirebaseDBUser(uid: String,userData: Dictionary<String, String>){
        
        REF_USERS.child(uid).updateChildValues(userData)
    }
}
