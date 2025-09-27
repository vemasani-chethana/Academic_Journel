CREATE DATABASE academicjournel;

USE academicjournel ;

/* CREATE TABLES */
CREATE TABLE academicjournel.user (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100) UNIQUE,
    PhoneNumber VARCHAR(20),
    Address TEXT,
    ProfilePicture VARCHAR(255),
    Bio TEXT,
    IsActive BOOLEAN DEFAULT TRUE,
    IsVerified BOOLEAN DEFAULT FALSE,
    DateJoined DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE academicjournel.Role (
    RoleID INT AUTO_INCREMENT PRIMARY KEY,
    RoleName VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE academicjournel.UserRole (
    UserID INT,
    RoleID INT,
    PRIMARY KEY (UserID, RoleID),
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE CASCADE,
    FOREIGN KEY (RoleID) REFERENCES Role(RoleID) ON DELETE CASCADE
);

CREATE TABLE academicjournel.Article (
    ArticleID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    Content TEXT,
    PublishedDate DATETIME,
    LastModified DATETIME,
    Category VARCHAR(100),
    Views INT DEFAULT 0,
    IsPublished BOOLEAN DEFAULT FALSE,
    IsFeatured BOOLEAN DEFAULT FALSE,
    DateCreated DATETIME DEFAULT CURRENT_TIMESTAMP,
    IsArchived BOOLEAN DEFAULT FALSE
);

CREATE TABLE academicjournel.AuthorArticle (
    UserID INT,
    ArticleID INT,
    PRIMARY KEY (UserID, ArticleID),
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE CASCADE,
    FOREIGN KEY (ArticleID) REFERENCES Article(ArticleID) ON DELETE CASCADE
);

CREATE TABLE academicjournel.Review (
    ReviewID INT AUTO_INCREMENT PRIMARY KEY,
    Content TEXT,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    ReviewDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    ReviewType VARCHAR(50),
    IsApproved BOOLEAN DEFAULT FALSE,
    UserID INT,
    ArticleID INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE SET NULL,
    FOREIGN KEY (ArticleID) REFERENCES Article(ArticleID) ON DELETE CASCADE
);

CREATE TABLE academicjournel.Comment (
    CommentID INT AUTO_INCREMENT PRIMARY KEY,
    Content TEXT,
    CommentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    IsApproved BOOLEAN DEFAULT FALSE,
    ParentCommentID INT,
    UserID INT,
    ArticleID INT,
    FOREIGN KEY (ParentCommentID) REFERENCES Comment(CommentID) ON DELETE CASCADE,
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE SET NULL,
    FOREIGN KEY (ArticleID) REFERENCES Article(ArticleID) ON DELETE CASCADE
);

CREATE TABLE academicjournel.Tag (
    TagID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE academicjournel.ArticleTag (
    ArticleID INT,
    TagID INT,
    PRIMARY KEY (ArticleID, TagID),
    FOREIGN KEY (ArticleID) REFERENCES Article(ArticleID) ON DELETE CASCADE,
    FOREIGN KEY (TagID) REFERENCES Tag(TagID) ON DELETE CASCADE
);

CREATE TABLE academicjournel.ArticleVersion (
    VersionID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(255),
    Content TEXT,
    VersionDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    UserID INT,
    ArticleID INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE SET NULL,
    FOREIGN KEY (ArticleID) REFERENCES Article(ArticleID) ON DELETE CASCADE
);

CREATE TABLE academicjournel.AuditTrail (
    AuditID INT AUTO_INCREMENT PRIMARY KEY,
    Action VARCHAR(100),
    ActionDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Changes TEXT,
    UserID INT,
    ArticleID INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE SET NULL,
    FOREIGN KEY (ArticleID) REFERENCES Article(ArticleID) ON DELETE CASCADE
);

CREATE TABLE academicjournel.Subscription (
    SubscriptionID INT AUTO_INCREMENT PRIMARY KEY,
    DateSubscribed DATETIME DEFAULT CURRENT_TIMESTAMP,
    IsActive BOOLEAN DEFAULT TRUE,
    UserID INT,
    ArticleID INT,
    FOREIGN KEY (UserID) REFERENCES User(UserID) ON DELETE CASCADE,
    FOREIGN KEY (ArticleID) REFERENCES Article(ArticleID) ON DELETE CASCADE
);


/* INSERT TABLES */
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

/* SAMPLE QURIES */

/* 1. List All Published Articles */
SELECT ArticleID, Title, PublishedDate 
FROM Article 
WHERE IsPublished = TRUE;
 
 /* 2. Count Articles Per Author */
SELECT u.Name, COUNT(aa.ArticleID) AS ArticleCount
FROM User u
JOIN AuthorArticle aa ON u.UserID = aa.UserID
GROUP BY u.UserID;

/* 3. Most Viewed Articles (Top 5) */
SELECT Title, Views 
FROM Article 
ORDER BY Views DESC 
LIMIT 5;

/* 4. Recent Comments on an Article */
SELECT c.Content, c.CommentDate, u.Name AS Commenter
FROM Comment c
JOIN User u ON c.UserID = u.UserID
WHERE c.ArticleID = 1
ORDER BY c.CommentDate DESC;

/* 5. Get All Tags for an Article */
SELECT t.Name 
FROM Tag t
JOIN ArticleTag at ON t.TagID = at.TagID
WHERE at.ArticleID = 2;

