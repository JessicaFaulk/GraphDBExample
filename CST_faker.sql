-- -- Create a demo version of the graph data base in CST


CREATE DATABASE CST_FAKE;
GO

USE CST_FAKE;
GO


-- Create the NODE tables to store datapoints for each master

CREATE TABLE INCIDENT (
	reportID INT PRIMARY KEY IDENTITY, 
	incidentDate DATETIME NOT NULL,
	incident_description NVARCHAR(100)
	) as NODE;


CREATE TABLE OFFENSE (
	offenseID INT PRIMARY KEY IDENTITY, 
	attempted NVARCHAR(1),
	offense_description NVARCHAR(100), 

	) as NODE;



CREATE TABLE IncidentEvent (
	eventID INT PRIMARY KEY IDENTITY, 
	eventCode NVARCHAR(20) NOT NULL, 
	event_notes NVARCHAR(256) NULL
	) as NODE;


CREATE TABLE PERSON (
	MNI INT PRIMARY KEY IDENTITY, 
	firstName NVARCHAR(25) NOT NULL,
	lastName NVARCHAR(25) NOT NULL,
	race NVARCHAR(3) NOT NULL,
	sex NVARCHAR(1) NOT NULL, 
	phoneHome NVARCHAR(10),
	phoneCell NVARCHAR(10)
	) AS NODE;


CREATE TABLE LOCATION (
	MLI INT PRIMARY KEY IDENTITY, 
	address NVARCHAR(25) NOT NULL,
	building NVARCHAR(25),
	city NVARCHAR (25),
	state NVARCHAR (2),
	zip NVARCHAR(5),
	reportDistrict NVARCHAR(25),
	beat NVARCHAR(10)
	) AS NODE;



CREATE TABLE VEHICLE (
	MVI INT PRIMARY KEY IDENTITY, 
	licensePlate NVARCHAR(25),
	VIN NVARCHAR(25),
	make NVARCHAR (25),
	model NVARCHAR(25),
	color NVARCHAR(10),
	year NVARCHAR(4)
	) AS NODE;


CREATE TABLE ORGANIZATION (
	MOI INT PRIMARY KEY IDENTITY, 
	businessName NVARCHAR(25) NOT NULL,
	phone NVARCHAR(10), 
	phoneOther NVARCHAR (10)
	) AS NODE;


CREATE TABLE PROPERTY (
	MPI INT PRIMARY KEY IDENTITY, 
	description NVARCHAR(100) NOT NULL,
	class NVARCHAR(25) NOT NULL,
	make NVARCHAR (25),
	model NVARCHAR(25),
	status NVARCHAR(25) NOT NULL,
	value DECIMAL(10, 2),  
	serialNo NVARCHAR (50)
	) AS NODE;

	
CREATE TABLE OFFICER (
	UserID INT PRIMARY KEY IDENTITY, 
	Name NVARCHAR(50)
	) AS NODE; 



------------------------------------------------------------------------------------------------------------------
-- Insert some sample records to be able to create linkages

-- Incident record
INSERT INTO INCIDENT (incidentDate, incident_description)
VALUES ('2026-06-24', 'Burglary at residential property');
-- Offense record
INSERT INTO OFFENSE (attempted, offense_description)
VALUES ('Y', '19.0a Whatever Here');
-- IncidentEvent hub record
INSERT INTO IncidentEvent (eventCode, event_notes)
VALUES ('EVT-1001', 'Main burglary event');
-- Person record 1
INSERT INTO PERSON (firstName, lastName, race, sex, phoneHome, phoneCell)
VALUES ('Boaty', 'McBoatface', 'WHT', 'F', '5555551234', '5555551234');
-- Person record 2
INSERT INTO PERSON (firstName, lastName, race, sex, phoneHome, phoneCell)
VALUES ('Mickey', 'Mouse', 'BLK', 'M', '5555551244', '5555551255');

-- Location record 1
INSERT INTO LOCATION (address, city, state, zip)
VALUES('123 place dr', 'Austin', 'TX', '75657');

-- Location record 2
INSERT INTO LOCATION (address, city, state, zip)
VALUES('143 place dr', 'Austin', 'TX', '75657');

-- Vehicle record
INSERT INTO VEHICLE (licensePlate, make, model, color, year)
VALUES ('123-ABC', 'BMW', 'i3', 'BLK/WHT', '2017');

-- ORG record
INSERT INTO ORGANIZATION (businessName)
VALUES ('Waffle House');

-- PROPERTY record
INSERT INTO PROPERTY (description, class, make, status, value)
VALUES ('Acer Computer', 'Computer/Electronics', 'Acer', 'seized', '1000.11');

-- OFFICER record
INSERT INTO OFFICER (Name)
VALUES ('Jessica');








-------------------------------------------------------------------------------------------------------------------
-- Create the EDGE tables for the relationships ----- CST uses multi-node links as well aka hyper edges
/*
------------------ Sample model with Hyper Edges -------------------------
(Person) ──[LinkedTo]──> (IncidentEvent) <──[LinkedTo]── (Property)
(Location) ──[LinkedTo]──> (IncidentEvent) <──[LinkedTo]── (Vehicle)
(Organization) ──[LinkedTo]──> (IncidentEvent)
(Incident) ──[Represents]──> (IncidentEvent)
*/

-- generic entity to an incidentEvent
CREATE TABLE LinkedTo (
role NVARCHAR(50), 
involvementType NVARCHAR(50) NULL,
dateLinked DateTime DEFAULT GETDATE(), 
notes NVARCHAR(100)
) as EDGE;

-- incidentEvent --> incident
CREATE TABLE Represents (
notes NVARCHAR(50) NULL,
dateLinked DateTime DEFAULT GETDATE()
) as EDGE;





------------------------------------------------------------------------------------------
-- Generate linkages between the different records

-- Link Incident to Event
INSERT INTO Represents ($from_id, $to_id)
SELECT i.$node_id, e.$node_id
FROM Incident i, IncidentEvent e
WHERE i.incident_Description LIKE '%Burglary%' AND e.EventCode = 'EVT-2002';

-- Link Incident to Event
INSERT INTO Represents ($from_id, $to_id)
SELECT i.$node_id, e.$node_id
FROM Incident i, IncidentEvent e
WHERE e.EventCode = 'EVT-2002';


--- Create LinkedTo

-- Link person as victim
INSERT INTO LinkedTo ($from_id, $to_id, Role, Notes)
SELECT p.$node_id, e.$node_id, 'Victim', 'Reported stolen TV'
FROM Person p, IncidentEvent e
WHERE p.MNI = 1 AND e.EventCode = 'EVT-2002';

-- Link person as suspect
INSERT INTO LinkedTo ($from_id, $to_id, Role, Notes)
SELECT p.$node_id, e.$node_id, 'Suspect', 'Seen near the property'
FROM Person p, IncidentEvent e
WHERE p.MNI = 1 AND e.EventCode = 'EVT-2002';

-- Link property 
INSERT INTO LinkedTo ($from_id, $to_id, InvolvementType)
SELECT pr.$node_id, e.$node_id, 'Stolen'
FROM Property pr, IncidentEvent e
WHERE pr.class like '%Electronics%' AND e.EventCode = 'EVT-2002';

-- Link property 
INSERT INTO LinkedTo ($from_id, $to_id, InvolvementType)
SELECT pr.$node_id, p.$node_id, 'Owned By'
FROM Property pr, Person p
WHERE p.mni = 1 AND pr.class like '%Electronics%';

-- Link location
INSERT INTO LinkedTo ($from_id, $to_id, InvolvementType)
SELECT l.$node_id, e.$node_id, 'Crime Scene'
FROM Location l, IncidentEvent e
WHERE l.Address = '123 place dr' AND e.EventCode = 'EVT-1001';

-- Link organization
INSERT INTO LinkedTo ($from_id, $to_id, Role)
SELECT o.$node_id, e.$node_id, 'Investigating'
FROM Organization o, IncidentEvent e
WHERE o.businessName = 'Waffle House' AND e.EventCode = 'EVT-1001';

-- Link organization to a location
INSERT INTO LinkedTo ($from_id, $to_id, Role)
SELECT o.$node_id, l.$node_id, 'Located at'
FROM Organization o, Location l
WHERE l.Address = '143 place dr' AND o.businessName = 'Waffle House' ;

-- Link vehicle
INSERT INTO LinkedTo ($from_id, $to_id, Role)
SELECT v.$node_id, e.$node_id, 'Suspect Vehicle'
FROM Vehicle v, IncidentEvent e
WHERE v.licensePlate = '123-ABC' AND e.EventCode = 'EVT-1001';

