CREATE DATABASE IF NOT EXISTS safehaven_db;
USE safehaven_db;

CREATE TABLE IF NOT EXISTS users (
    userID INT AUTO_INCREMENT PRIMARY KEY,
    fullName VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    role ENUM('Admin', 'Member') NOT NULL,
    isLocked BOOLEAN DEFAULT FALSE,
    failedAttempts INT DEFAULT 0,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS shelters (
    shelterID INT AUTO_INCREMENT PRIMARY KEY,
    providerID INT NOT NULL,
    shelterName VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(100) DEFAULT '',
    totalCapacity INT NOT NULL,
    currentAvailableBeds INT NOT NULL,
    isActive BOOLEAN DEFAULT TRUE,
    createdAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (providerID) REFERENCES users(userID) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS requests (
    requestID INT AUTO_INCREMENT PRIMARY KEY,
    shelterID INT NOT NULL,
    requesterName VARCHAR(100) NOT NULL,
    requesterPhone VARCHAR(20),
    numberOfPeople INT DEFAULT 1,
    status ENUM('Pending', 'Fulfilled') DEFAULT 'Pending',
    notes TEXT,
    requestedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (shelterID) REFERENCES shelters(shelterID) ON DELETE CASCADE
);
