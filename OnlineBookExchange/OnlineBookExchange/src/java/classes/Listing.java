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

public abstract class Listing {

 private final int ownerId;
private final String title;
private final String author;
private final String edition;
private final String courseCode;
private final String department;
private final String category;
private final String bookCondition;
private final String listingType;   
private final Double price;         
private final String imageUrl;
private final Date expiryDate;


    public Listing(int ownerId,
                   String title,
                   String author,
                   String edition,
                   String courseCode,
                   String department,
                   String category,
                   String bookCondition,
                   String listingType,
                   Double price,
                   String imageUrl,
                   Date expiryDate) {

        this.ownerId       = ownerId;
        this.title         = title;
        this.author        = author;
        this.edition       = edition;
        this.courseCode    = courseCode;
        this.department    = department;
        this.category      = category;
        this.bookCondition = bookCondition;
        this.listingType   = listingType;
        this.price         = price;
        this.imageUrl      = imageUrl;
        this.expiryDate    = expiryDate;
    }

    public int getOwnerId() { return ownerId; }
    public String getTitle() { return title; }
    public String getAuthor() { return author; }
    public String getEdition() { return edition; }
    public String getCourseCode() { return courseCode; }
    public String getDepartment() { return department; }
    public String getCategory() { return category; }
    public String getBookCondition() { return bookCondition; }
    public String getListingType() { return listingType; }
    public Double getPrice() { return price; }
    public String getImageUrl() { return imageUrl; }
    public Date getExpiryDate() { return expiryDate; }
}
