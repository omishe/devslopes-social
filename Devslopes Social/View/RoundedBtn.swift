//
//  RoundedButton.swift
//  Devslopes Social
//
//  Created by Omishe Hernandez on 25/05/26.
//

import UIKit

class RoundedBtn: UIButton {

    override func awakeFromNib() {
        super.awakeFromNib()
        
        layer.shadowColor = UIColor(red: SHADOW_GRAY, green: SHADOW_GRAY, blue: SHADOW_GRAY, alpha: 0.6).cgColor
        layer.shadowOpacity = 0.8
        layer.shadowRadius = 5.0
        layer.shadowOffset = CGSize(width: 1.0, height: 1.0)
        layer.cornerRadius = self.frame.size.width / 2
        imageView?.contentMode = .scaleAspectFit
        clipsToBounds = true
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        
        layer.cornerRadius = self.frame.size.width / 2
        clipsToBounds = true
    }
    
}
