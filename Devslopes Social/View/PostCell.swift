//
//  PostCell.swift
//  Devslopes Social
//
//  Created by Omishe Hernandez on 30/05/26.
//

import UIKit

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
    
    func configureCell(post: Post){
        
        self.post = post
        self.caption.text = post.caption
        self.likesLbl.text = "\(post.likes)"
    }

}
