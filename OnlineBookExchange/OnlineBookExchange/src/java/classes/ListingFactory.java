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

public class ListingFactory {

    public static Listing createListing(
            String type,
            int ownerId,
            String title,
            String author,
            String edition,
            String courseCode,
            String department,
            String category,
            String bookCondition,
            Double price,
            String imageUrl,
            Date expiryDate) {

        if ("sell".equalsIgnoreCase(type)) {
            if (price == null) {
                throw new IllegalArgumentException("Price is required for sell listings");
            }

            return new SellListing(
                    ownerId,
                    title,
                    author,
                    edition,
                    courseCode,
                    department,
                    category,
                    bookCondition,
                    price,
                    imageUrl,
                    expiryDate
            );

        } else if ("exchange".equalsIgnoreCase(type)) {

            return new ExchangeListing(
                    ownerId,
                    title,
                    author,
                    edition,
                    courseCode,
                    department,
                    category,
                    bookCondition,
                    imageUrl,
                    expiryDate
            );

        } else {
            throw new IllegalArgumentException("Unknown listing type: " + type);
        }
    }
}


