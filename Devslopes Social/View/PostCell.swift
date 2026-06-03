//
//  PostCell.swift
//  Devslopes Social
//
//  Created by Omishe Hernandez on 30/05/26.
//

import UIKit
import FirebaseStorage

class PostCell: UITableViewCell {
    
    @IBOutlet weak var profileImage:UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var postImage: UIImageView!
    @IBOutlet weak var caption: UILabel!
    @IBOutlet weak var likesLbl: UILabel!
    
    var post:Post?

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.userNameLbl.text = "Texto de prueba"
        self.caption.text = "Texto de prueba"
        self.likesLbl.text = "800"
    }
    
    func configureCell(post: Post, img: UIImage? = nil){
        
        self.post = post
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
    }

}
