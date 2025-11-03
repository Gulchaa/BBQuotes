//
//  StringExt.swift
//  BBQuotes
//
//  Created by Gulchin Ibragimli on 18.03.25.
//

extension String {
    func removeSpaces() -> String {
        self.replacingOccurrences(of: " ", with: "")
    }
    
    func removeCaseAndSpace() -> String{
        self.removeSpaces().lowercased()
    }
}
