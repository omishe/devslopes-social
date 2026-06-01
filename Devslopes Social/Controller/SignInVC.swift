//
//  ViewController.swift
//  Devslopes Social
//
//  Created by Omishe Hernandez on 21/05/26.
//

import UIKit
import FBSDKCoreKit
import FBSDKLoginKit
import FirebaseCore
import FirebaseAuth
import FacebookLogin
import SwiftKeychainWrapper


class SignInVC: UIViewController, UITextFieldDelegate {
    
    
    @IBOutlet weak var emailField: FancyField!
    @IBOutlet weak var pwdField: FancyField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        emailField.delegate = self
        pwdField.delegate = self
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        
        view.addGestureRecognizer(tap)
        
        if let token = AccessToken.current,
              !token.isExpired {
              // User is logged in, do work such as go to next view controller.
            print("User already logged in...")
          }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(true)
        
        if let _ = KeychainWrapper.standard.string(forKey: KEY_ID) {
            print("OMISHE: You are Signed In early...")
            self.performSegue(withIdentifier: "goToFeed", sender: nil)
        }
    }
    
    @objc func dismissKeyboard(){
        view.endEditing(true)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    @IBAction func facebookBtnTapped(_ sender: RoundedBtn) {
        
        let facebookLogin = LoginManager()
        
        facebookLogin.logIn(permissions: ["public_profile", "email"], from: self){ (result, error) in
            
            if error != nil {
                print("OMISHE: Unable to authenticate with Facebook - \(error)")
            } else if result?.isCancelled == true {
                print("OMISHE: User cancelled Facebook authentication")
            } else {
                print("OMISHE: Successfully authenticated with Facebook")
                
                if AccessToken.current != nil {
                    
                    if let credential = result?.token {
                        let freshTokenString = credential.tokenString
                        
                        let myToken = FacebookAuthProvider.credential(withAccessToken: freshTokenString)
                        
                        self.firebaseAuth(myToken)
                        
                    }
                }
            }
        }
        
    }
    
    func firebaseAuth(_ credential: AuthCredential){
        
        Auth.auth().signIn(with: credential, completion: { (user, error)  in
            
            if error != nil {
                print("OMISHE: Unable to authenticate with Firebase - \(error)")
            } else {
                print("OMISHE: Successfully authenticated with Firebase")
            }
            
        })
    }
    
    
    @IBAction func signInTapped(_ sender: Any) {
        
        if let email = emailField.text, let pwd = pwdField.text {
            
            Auth.auth().signIn(withEmail: email, password: pwd){ (authResult , error) in
                
                if error != nil {
                    print("OMISHE: Error sign-in with Email: \(email) user authenticated with Firebase")
                    
                    Auth.auth().createUser(withEmail: email, password: pwd, completion: { (authResult, error) in
                        
                        if error != nil {
                            print("OMISHE: Unable to register to Firebase using email: \(email)")
                        } else {
                            print("OMISHE: Successfully registered with email: \(email)")
                            
                            if let authResult = authResult {
                                
                                let userData = ["provider": authResult.user.providerID]
                                self.completeSignIn(id: authResult.user.uid, userData: userData)
                            }
                        }
                    })
                } else if error == nil {
                    
                    print("OMISHE: Signed-in with Email: \(email) user authenticated with Firebase, OK!!")
                    
                    if let authResult = authResult {
                        
                        let userData = ["provider": authResult.user.providerID]
                        self.completeSignIn(id: authResult.user.uid, userData: userData)
                    }
                }
            }
        }
    }
    
    func completeSignIn(id: String, userData: Dictionary<String, String>){
        
       // DataService.ds.createFirebaseDBUser(uid: UUID().uuidString , userData: userData)
        
        DataService.ds.createFirebaseDBUser(uid: id, userData: userData)
        
        let keychainResult = KeychainWrapper.standard.set(id, forKey: KEY_ID)
        print("OMISHE: Data saved to keychain: \(keychainResult)")
        self.performSegue(withIdentifier: "goToFeed", sender: nil)
    }
}

