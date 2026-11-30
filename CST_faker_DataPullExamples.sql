----------------------------------------------------------------

-- Query Pull Example with fake data


/*----- Simple pull (one hop)
SELECT 
		p.firstName,
		p.lastName, 
		i.incident_description, 
		lt.Role
FROM Person p, LinkedTo lt, IncidentEvent e, Represents r, Incident i
WHERE MATCH(p-(lt)->e AND i-(r)->e);
*/


----- Transversal pull (multiple hops)
-- Show all properties linked to incidents with a suspect named 'Mickey'

SELECT distinct
	i.incidentDate as incidentDate,
	p.firstName || p.lastName as fullName, 
	pr.Class, 
	pr.Description, 
	i.incident_Description, 
	lpr.InvolvementType as property_invovlement,
	lp.InvolvementType as person_invovlement
FROM Person p, LinkedTo lp, IncidentEvent e, LinkedTo lpr, Property pr, Represents r, Incident i

WHERE MATCH
			(
			p-(lp)->e<-(lpr)-pr  -- use the persons name to find all property associated with them through the following path:  Person -> (linkedTo) -> incidentEvent -> (linkedTo) -> Property
			AND 
			i-(r)->e -- use incident -> represents -> event
			)

  AND p.firstName = 'Boaty' AND p.lastName = 'McBoatface' AND lpr.InvolvementType = 'Stolen';




  SELECT distinct
	i.incidentDate as incidentDate,
	p.firstName || p.lastName as fullName, 
	pr.Class, 
	pr.Description, 
	i.incident_Description, 
	lpr.InvolvementType as property_invovlement,
	lp.InvolvementType as person_invovlement
FROM Person p, LinkedTo lp, IncidentEvent e, LinkedTo lpr, Property pr, Represents r, Incident i

WHERE MATCH
			(
			p-(lp)->e<-(lpr)-pr  -- use the persons name to find all property associated with them through the following path:  Person -> (linkedTo) -> incidentEvent -> (linkedTo) -> Property
			AND 
			i-(r)->e -- use incident -> represents -> event
			)

  AND p.firstName = 'Boaty' AND p.lastName = 'McBoatface' AND lpr.InvolvementType = 'Stolen' AND pr.Description = 'Smartphone';


  -----------------------------------------------------------------------------------------------------------------------------------------------------
  SELECT 
    p.firstName AS Person,
    lt.Role,
    i.incident_Description AS Incident
FROM LinkedTo lt
JOIN Person p ON p.$node_id = lt.$from_id
JOIN IncidentEvent e ON e.$node_id = lt.$to_id
JOIN Represents r ON e.$node_id = r.$to_id
JOIN Incident i ON i.$node_id = r.$from_id;

SELECT * FROM LinkedTo;
SELECT $node_id, * FROM Person;
SELECT $node_id, * FROM IncidentEvent;

-- Person to Event
SELECT p.firstName, e.EventCode
FROM Person p, LinkedTo lp, IncidentEvent e
WHERE MATCH(p-(lp)->e);


-- Event to Property
SELECT e.EventCode, pr.Description
FROM IncidentEvent e, LinkedTo lpr, Property pr
WHERE MATCH(e-(lpr)->pr);

-- Incident to Event
SELECT i.incident_Description, e.EventCode
FROM Incident i, Represents r, IncidentEvent e
WHERE MATCH(i-(r)->e);

SELECT e.EventCode, pr.Description, lt.InvolvementType
FROM IncidentEvent e, LinkedTo lt, Property pr
WHERE MATCH(e-(lt)->pr);
