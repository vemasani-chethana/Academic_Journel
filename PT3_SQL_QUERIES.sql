/* Tables = article, articletag, articleversion, audittrail, authorarticle, 
			comment, review, role, subscription, tag, user, userrole. */
CREATE DATABASE academicjournel;

USE academicjournel ;
            
/* 1. Populate your tables with sample data using INSERT statements. */
select * from academicjournel.article;
select * from academicjournel.articletag;
select * from academicjournel.articleversion;
select * from academicjournel.audittrail;
select * from academicjournel.authorarticle;
select * from academicjournel.comment;
select * from academicjournel.review;
select * from academicjournel.role;
select * from academicjournel.subscription;
select * from academicjournel.tag;
select * from academicjournel.user;
select * from academicjournel.userrole;

            
/* INSERT Queries */
INSERT INTO User (Name, Email, PhoneNumber, Address, ProfilePicture, Bio) VALUES 
('Alice Johnson', 'alice@example.com', '1234567890', '123 Main St', 'alice.jpg', 'Researcher in AI'),
('Bob Smith', 'bob@example.com', '9876543210', '456 Oak Ave', 'bob.jpg', 'Editor and Reviewer'),
('Charlie Lee', 'charlie@example.com', '5553332222', '789 Pine Rd', 'charlie.jpg', 'ML enthusiast');

INSERT INTO academicjournel.Role (RoleName) VALUES 
('Author'),
('Editor'),
('Reviewer');

INSERT INTO academicjournel.UserRole (UserID, RoleID) VALUES 
(1, 1), -- Alice: Author
(2, 2), -- Bob: Editor
(2, 3), -- Bob: Reviewer
(3, 1); -- Charlie: Author

INSERT INTO academicjournel.Article (Title, Content, PublishedDate, LastModified, Category, Views, IsPublished, IsFeatured) VALUES 
('AI and the Future of Education', 'Detailed article content here...', '2024-03-01', '2024-03-02', 'Artificial Intelligence', 150, TRUE, TRUE),
('Climate Change and Sea Levels', 'Scientific analysis on climate data...', '2024-03-05', '2024-03-07', 'Environment', 100, TRUE, FALSE);

INSERT INTO academicjournel.AuthorArticle (UserID, ArticleID) VALUES 
(1, 1), -- Alice authored AI article
(3, 2); -- Charlie authored Climate article

INSERT INTO academicjournel.Review (Content, Rating, ReviewType, IsApproved, UserID, ArticleID) VALUES 
('Excellent research and well-structured.', 5, 'Peer Review', TRUE, 2, 1),
('Needs more references and clarity.', 3, 'Double-Blind', TRUE, 2, 2);

INSERT INTO academicjournel.Comment (Content, IsApproved, ParentCommentID, UserID, ArticleID) VALUES 
('Very informative read!', TRUE, NULL, 3, 1),
('Thanks! I appreciate the feedback.', TRUE, 1, 1, 1);

INSERT INTO academicjournel.Tag (Name) VALUES 
('AI'),
('Education'),
('Climate'),
('Environment');

INSERT INTO academicjournel.ArticleTag (ArticleID, TagID) VALUES 
(1, 1), -- AI
(1, 2), -- Education
(2, 3), -- Climate
(2, 4); -- Environment

INSERT INTO academicjournel.ArticleVersion (Title, Content, UserID, ArticleID) VALUES 
('AI and the Future of Education - v1', 'Initial draft content...', 1, 1),
('Climate Change and Sea Levels - v1', 'First version of climate article...', 3, 2);

INSERT INTO academicjournel.AuditTrail (Action, Changes, UserID, ArticleID) VALUES 
('Create Article', 'Added new article on AI', 1, 1),
('Update Article', 'Updated Climate data and figures', 3, 2);

INSERT INTO academicjournel.Subscription (UserID, ArticleID) VALUES 
(1, 2), -- Alice subscribed to Charlie’s article
(3, 1); -- Charlie subscribed to Alice’s article            
            
/* 2. Write 5–10 SELECT queries to demonstrate:
  • Article lookup by keyword/author/category
  • Review listings
  • Filtering by issue or status
Begin implementing your unique group feature. */

/* 2.1 Article lookup by keyword/author/category - Most Viewed Article */
SELECT ArticleID, Title, Views
FROM academicjournel.Article
ORDER BY Views DESC
LIMIT 5;

/* 2.2 Article lookup by keyword/author/category - Article lookup by "Title" */
SELECT ArticleID, Title, Content
FROM academicjournel.Article
WHERE Title LIKE '%AI and the Future of Education%';


/* 2.3 Review listings - Articles with Highest Average Review Ratings. */
SELECT a.ArticleID, a.Title, AVG(r.Rating) AS AvgRating
FROM academicjournel.Article a
JOIN academicjournel.Review r ON a.ArticleID = r.ArticleID
WHERE r.IsApproved = TRUE
GROUP BY a.ArticleID, a.Title
ORDER BY AvgRating DESC
LIMIT 5;

/* 2.4 Review listings - Review with article titles and reviewer information */
SELECT r.ReviewID, a.Title AS ArticleTitle, u.Name AS Reviewer, r.Rating, r.Content, r.ReviewDate
FROM academicjournel.Review r
JOIN academicjournel.Article a ON r.ArticleID = a.ArticleID
LEFT JOIN academicjournel.User u ON r.UserID = u.UserID
ORDER BY r.ReviewDate DESC;


/* 2.5 Filtering by issue or status - Filtered by only published Articles */
SELECT ArticleID, Title, PublishedDate
FROM academicjournel.Article
WHERE IsPublished = TRUE;

/* 2.6 Filtering by issue or status - Filtered by only featured Articles */
SELECT ArticleID, Title
FROM academicjournel.Article
WHERE IsFeatured = TRUE;

/* 2.7  Filtering by issue or status - Most Updated Articles */
SELECT a.ArticleID, a.Title, COUNT(at.AuditID) AS TotalUpdates
FROM academicjournel.Article a
JOIN academicjournel.AuditTrail at ON a.ArticleID = at.ArticleID
GROUP BY a.ArticleID, a.Title
ORDER BY TotalUpdates DESC;


/* UNIQUE FEATURE - Editorial Analytics */

CREATE OR REPLACE VIEW academicjournel.EditorialAnalyticsView AS
SELECT 
    a.ArticleID,
    a.Title,
    a.Category,
    a.Views,

    -- Average review rating (only if there are reviews)
    ROUND(AVG(DISTINCT r.Rating), 2) AS AvgRating,

    -- Total number of unique reviews
    COUNT(DISTINCT r.ReviewID) AS TotalReviews,

    -- Total number of unique comments
    COUNT(DISTINCT c.CommentID) AS TotalComments,

    -- Total number of unique revisions (audit records)
    COUNT(DISTINCT at.AuditID) AS TotalRevisions

FROM academicjournel.Article a

LEFT JOIN academicjournel.Review r ON a.ArticleID = r.ArticleID
LEFT JOIN academicjournel.Comment c ON a.ArticleID = c.ArticleID
LEFT JOIN academicjournel.AuditTrail at ON a.ArticleID = at.ArticleID

GROUP BY a.ArticleID, a.Title, a.Category, a.Views;

/* Finilize & test unique Feature: Edito EditorialAnalytics */
SELECT * FROM academicjournel.EditorialAnalyticsView;

/* SAMPLE QUERIES USING VIEW */
/* 1. Top most viewed articles */
SELECT * FROM academicjournel.EditorialAnalyticsView
ORDER BY Views DESC;
  
/* 2. Articles with highest average ratings.  */
SELECT * FROM academicjournel.EditorialAnalyticsView
WHERE TotalReviews > 0
ORDER BY AvgRating DESC;

/* 3.  Articles with Most Comments. */           
SELECT * FROM academicjournel.EditorialAnalyticsView
ORDER BY TotalComments DESC;
