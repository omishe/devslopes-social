//
//  FeedVC.swift
//  Devslopes Social
//
//  Created by Omishe Hernandez on 29/05/26.
//

import Foundation
import UIKit
import SwiftKeychainWrapper
import FirebaseStorage
internal import FirebaseDatabase

class FeedVC: UIViewController, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var imageAdd: CircleView!
    
    @IBOutlet weak var captionField: FancyField!
    
    var posts = [Post]()
    var imagePicker: UIImagePickerController!
    static var imageCache: NSCache<NSString, UIImage> = NSCache()
    var imageSelected = false

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        
        view.addGestureRecognizer(tap)
        
        tableView.delegate = self
        tableView.dataSource = self
        
        imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = true
        imagePicker.delegate = self
        
        DataService.ds.REF_POSTS.observe(.value, with: { (snapshot) in
            
            if let snapshot = snapshot.children.allObjects as? [DataSnapshot]{
                
                for snap in snapshot {
                    dump("SNAP: \(snap.value!)")
                    
                    if let postDict = snap.value as? Dictionary<String, Any> {
                        
                        let key = snap.key
                        let post = Post(posteKey: key, postData: postDict)
                        self.posts.append(post)
                    }
                }
            }
            
            self.tableView.reloadData()
        })
    }
    
    @objc func dismissKeyboard(){
        view.endEditing(true)
    }
    
    
    @IBAction func addImageTapped(_ sender: Any) {
        
        present(imagePicker, animated: true, completion: nil)
    }
    
    @IBAction func signOutTapped(_ sender: UIButton) {
        
        let keyChainResult = KeychainWrapper.standard.removeObject(forKey: KEY_ID)
        print("OMISHE: You are logout!! Result: \(keyChainResult)")
        performSegue(withIdentifier: "goToSignIn", sender: nil)
    }
    
    
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return posts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let post = posts[indexPath.row]
        
        if let cell = tableView.dequeueReusableCell(withIdentifier: "PostCell") as? PostCell {
            
            if let img = FeedVC.imageCache.object(forKey: post.imageUrl as NSString){
                cell.configureCell(post: post, img: img)
            } else {
                cell.configureCell(post: post)
            }
            return cell
        }
        
        return PostCell()
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let image = info[UIImagePickerController.InfoKey.editedImage] as? UIImage {
            
            imageAdd.image = image
            imageSelected = true
        } else {
            print("OMISHE: A valid image wasn´t selected")
        }
        
        imagePicker.dismiss(animated: true, completion: nil)
    }
    
    
    @IBAction func postBtnTapped(_ sender: Any){
        
        view.endEditing(true)
        
        guard let caption = captionField.text, caption != "" else {
            
            print("OMISHE: caption must be entered")
            return
        }
        
        guard let img = imageAdd.image, imageSelected else {
            
            print("OMISHE: An image must be selected")
            return
        }
        
        if let imgData = img.jpegData(compressionQuality: 0.2){
            
            let imgUuid = UUID().uuidString
            let metaData = StorageMetadata()
            metaData.contentType = "image/jpeg"
            
            let storageRef = DataService.ds.REF_POST_IMAGES.child(imgUuid)
            
            storageRef.putData(imgData, metadata: metaData){
                (metadata, error) in
                
                self.imageSelected = false
                
                if error != nil {
                    print("OMISHE: Unable to upload image to Firebase storage")
                } else {
                    print("OMISHE: Successfully uploaded to Firebase storage")
                    
                    storageRef.downloadURL{ (url, error) in
                        
                        //dump("OMISHE: URL(\(url)")
                        
                        guard let downloadURL = url else {
                            print("OMISHE: Error requesting downloadURL")
                            return
                        }
                        
                        let urlString = downloadURL.absoluteString
                        
                        self.postToFirebase(imgUrl: urlString)
                    }
                }
            }
        }
    }
    
    func postToFirebase(imgUrl: String){
        
        let post: Dictionary<String, Any> = [
            "caption": captionField.text!,
            "imageUrl": imgUrl,
            "likes": 0
        ]
        
        let firebasePost = DataService.ds.REF_POSTS.childByAutoId()
        firebasePost.setValue(post)
        
        captionField.text = ""
        imageAdd.image = UIImage(named: "add-image")
        
        posts = []
        
        tableView.reloadData()
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
