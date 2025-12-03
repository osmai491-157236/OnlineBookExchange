/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package classes;

/**
 *
 * @author USER
 */
import java.sql.Date;

public class ExchangeListing extends Listing {

    public ExchangeListing(int ownerId,
                           String title,
                           String author,
                           String edition,
                           String courseCode,
                           String department,
                           String category,
                           String bookCondition,
                           String imageUrl,
                           Date expiryDate) {

        super(ownerId, title, author, edition,
              courseCode, department, category,
              bookCondition, "exchange", null, imageUrl, expiryDate);
    }
}

