//
//  PostCell.swift
//  Devslopes Social
//
//  Created by Omishe Hernandez on 30/05/26.
//

import UIKit
import FirebaseStorage
internal import FirebaseDatabase

class PostCell: UITableViewCell {
    
    @IBOutlet weak var profileImage:UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var postImage: UIImageView!
    @IBOutlet weak var caption: UILabel!
    @IBOutlet weak var likesLbl: UILabel!
    @IBOutlet weak var likeImg: UIImageView!
    
    var post:Post?
    //let likesRef = DataService.ds.REF_USER_CURRENT.child("likes").child(post?.postKey)
    var likesRef = DataService.ds.REF_USER_CURRENT
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(likeTapped))
        tap.numberOfTapsRequired = 1
        likeImg.addGestureRecognizer(tap)
        likeImg.isUserInteractionEnabled = true
    }
    
    @objc func likeTapped(sender: UITapGestureRecognizer){
        
        
        likesRef.observeSingleEvent(of: .value, with: { (snapshot) in
            
            if let _ = snapshot.value as? NSNull {
                
                self.likeImg.image = UIImage(named: "filled-heart")
                self.post?.adjustLikes(addLike: true)
                self.likesRef.setValue(true)
            } else {
                
                self.likeImg.image = UIImage(named: "empty-heart")
                self.post?.adjustLikes(addLike: false)
                self.likesRef.removeValue()
            }
        })
    }
    
    func configureCell(post: Post, img: UIImage? = nil){
        
        self.post = post
        likesRef = DataService.ds.REF_USER_CURRENT.child("likes").child(post.postKey)
        
        self.caption.text = post.caption
        self.likesLbl.text = "\(post.likes)"
        
        if img != nil {
            self.postImage.image = img
        } else {
            
            let ref = Storage.storage().reference(forURL: post.imageUrl)
            ref.getData(maxSize: 2 * 1024 * 1024, completion: { (data, error) in
                
                if error != nil {
                    print("OMISHE: Unable to download image from Firebase Storage")
                } else {
                    print("OMISHE: Image downloaded from Firebase Storage")
                    
                    if let imgData = data {
                        if let img = UIImage(data: imgData){
                            self.postImage.image = img
                            FeedVC.imageCache.setObject(img, forKey: post.imageUrl as NSString)
                        }
                    }
                }
            })
        }
        
        likesRef.observeSingleEvent(of: .value, with: { (snapshot) in
            
            if let _ = snapshot.value as? NSNull {
                
                self.likeImg.image = UIImage(named: "empty-heart")
            } else {
                
                self.likeImg.image = UIImage(named: "filled-heart")
            }
        })
    }

}
