CREATE DATABASE biblioteca_telos;
USE biblioteca_telos;
CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    author VARCHAR(100) NOT NULL,
    genre VARCHAR(50),
    published_year YEAR,
    available BOOLEAN DEFAULT TRUE
);
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
);
CREATE TABLE Loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE,

    CONSTRAINT fk_book
        FOREIGN KEY (book_id) REFERENCES Books(book_id),

    CONSTRAINT fk_user
        FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
INSERT INTO Books (title, author, genre, published_year)
VALUES ('1984', 'George Orwell', 'Fiction', 1949);
UPDATE Books
SET genre = 'Dystopian'
WHERE book_id = 1;
DELETE FROM Books WHERE book_id = 1;
SELECT * FROM Books WHERE author LIKE '%Orwell%';
INSERT INTO Users (name, email)
VALUES ('Ana Silva', 'ana@telos.com');
SELECT available FROM Books WHERE book_id = 1;
DELIMITER $$

CREATE PROCEDURE LoanBook (
    IN p_book_id INT,
    IN p_user_id INT
)
BEGIN
    IF (SELECT available FROM Books WHERE book_id = p_book_id) = TRUE THEN
        INSERT INTO Loans (book_id, user_id, loan_date)
        VALUES (p_book_id, p_user_id, CURDATE());

        UPDATE Books
        SET available = FALSE
        WHERE book_id = p_book_id;
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Livro indisponível para empréstimo';
    END IF;
END $$

DELIMITER ;
CALL LoanBook(1, 1);
DELIMITER $$

CREATE PROCEDURE ReturnBook (
    IN p_book_id INT
)
BEGIN
    UPDATE Loans
    SET return_date = CURDATE()
    WHERE book_id = p_book_id
      AND return_date IS NULL;

    UPDATE Books
    SET available = TRUE
    WHERE book_id = p_book_id;
END $$

DELIMITER ;
CALL ReturnBook(1);
SELECT b.title, u.name, l.loan_date
FROM Loans l
JOIN Books b ON l.book_id = b.book_id
JOIN Users u ON l.user_id = u.user_id
WHERE l.return_date IS NULL;
SELECT b.title
FROM Books b
WHERE b.available = FALSE;
SELECT u.name, COUNT(l.loan_id) AS total_loans
FROM Users u
JOIN Loans l ON u.user_id = l.user_id
GROUP BY u.user_id
ORDER BY total_loans DESC;
SELECT name
FROM Users
WHERE user_id IN (
    SELECT user_id
    FROM Loans
    GROUP BY user_id
    HAVING COUNT(*) > 3
);
DELIMITER $$

CREATE FUNCTION TotalLoans(p_user_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total INT;

    SELECT COUNT(*) INTO total
    FROM Loans
    WHERE user_id = p_user_id;

    RETURN total;
END $$

DELIMITER ;
SELECT name, TotalLoans(user_id) AS total_loans
FROM Users;
