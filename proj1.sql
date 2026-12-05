-- Before running drop any existing views
DROP VIEW IF EXISTS q0;
DROP VIEW IF EXISTS q1i;
DROP VIEW IF EXISTS q1ii;
DROP VIEW IF EXISTS q1iii;
DROP VIEW IF EXISTS q1iv;
DROP VIEW IF EXISTS q2i;
DROP VIEW IF EXISTS q2ii;
DROP VIEW IF EXISTS q2iii;
DROP VIEW IF EXISTS q3i;
DROP VIEW IF EXISTS q3ii;
DROP VIEW IF EXISTS q3iii;
DROP VIEW IF EXISTS q4i;
DROP VIEW IF EXISTS q4ii;
DROP VIEW IF EXISTS q4iii;
DROP VIEW IF EXISTS q4iv;
DROP VIEW IF EXISTS q4v;

-- Question 0
CREATE VIEW q0(era)
AS
  SELECT MAX(era) FROM pitching
;

-- Question 1i
CREATE VIEW q1i(namefirst, namelast, birthyear)
AS
  SELECT namefirst, namelast, birthyear FROM people WHERE weight > 300
;

-- Question 1ii
CREATE VIEW q1ii(namefirst, namelast, birthyear)
AS
  SELECT namefirst, namelast, birthyear FROM people WHERE namefirst LIKE '% %' ORDER BY namefirst, namelast
;

-- Question 1iii
CREATE VIEW q1iii(birthyear, avgheight, count)
AS
  SELECT birthyear, AVG(height), COUNT(*) FROM people GROUP BY birthyear ORDER BY birthyear
;

-- Question 1iv
CREATE VIEW q1iv(birthyear, avgheight, count)
AS
  SELECT birthyear, AVG(height), COUNT(*) FROM people GROUP BY birthyear HAVING AVG(height) > 70 ORDER BY birthyear
;

-- Question 2i
CREATE VIEW q2i(namefirst, namelast, playerid, yearid)
AS
  SELECT p.namefirst, p.namelast, p.playerid, h.yearid FROM people p JOIN halloffame h ON p.playerid=h.playerid WHERE h.inducted='Y' ORDER BY h.yearid DESC, p.playerid
;

-- Question 2ii
CREATE VIEW q2ii(namefirst, namelast, playerid, schoolid, yearid)
AS
  SELECT p.namefirst, p.namelast, p.playerid, c.schoolid, h.yearid FROM people p JOIN halloffame h ON p.playerid=h.playerid JOIN collegeplaying c ON p.playerid=c.playerid JOIN schools s ON c.schoolid=s.schoolid WHERE h.inducted='Y' AND s.schoolstate='CA' ORDER BY h.yearid DESC, c.schoolid, p.playerid
;

-- Question 2iii
CREATE VIEW q2iii(playerid, namefirst, namelast, schoolid)
AS
  SELECT DISTINCT p.playerid, p.namefirst, p.namelast, c.schoolid FROM people p JOIN halloffame h ON p.playerid=h.playerid LEFT JOIN collegeplaying c ON p.playerid=c.playerid WHERE h.inducted='Y' ORDER BY p.playerid DESC, c.schoolid
;

-- Question 3i
CREATE VIEW q3i(playerid, namefirst, namelast, yearid, slg)
AS
  SELECT p.playerid, p.namefirst, p.namelast, b.yearid, 1.0*(b.h+b.h2b+2*b.h3b+3*b.hr)/b.ab AS slg FROM batting b JOIN people p ON b.playerid=p.playerid WHERE b.ab>50 ORDER BY slg DESC, b.yearid, p.playerid LIMIT 10
;

-- Question 3ii
CREATE VIEW q3ii(playerid, namefirst, namelast, lslg)
AS
  SELECT p.playerid, p.namefirst, p.namelast, 1.0*SUM(b.h+b.h2b+2*b.h3b+3*b.hr)/SUM(b.ab) AS lslg FROM batting b JOIN people p ON b.playerid=p.playerid GROUP BY p.playerid HAVING SUM(b.ab)>50 ORDER BY lslg DESC, p.playerid LIMIT 10
;

-- Question 3iii
CREATE VIEW q3iii(namefirst, namelast, lslg)
AS
  WITH career AS (SELECT playerid, 1.0*SUM(h+h2b+2*h3b+3*hr)/SUM(ab) AS lslg FROM batting GROUP BY playerid HAVING SUM(ab)>50) SELECT p.namefirst, p.namelast, c.lslg FROM career c JOIN people p ON c.playerid=p.playerid WHERE c.lslg>(SELECT lslg FROM career WHERE playerid='mayswi01')
;

-- Question 4i
CREATE VIEW q4i(yearid, min, max, avg)
AS
  SELECT yearid, MIN(salary), MAX(salary), AVG(salary) FROM salaries GROUP BY yearid ORDER BY yearid
;

-- Question 4ii
CREATE VIEW q4ii(binid, low, high, count)
AS
  WITH bounds AS (SELECT MIN(salary) AS lo, MAX(salary) AS hi, (MAX(salary)-MIN(salary))/10.0 AS width FROM salaries WHERE yearid=2016)
SELECT b.binid, x.lo+b.binid*x.width, x.lo+(b.binid+1)*x.width, COUNT(s.salary)
FROM binids b CROSS JOIN bounds x LEFT JOIN salaries s ON s.yearid=2016 AND s.salary>=x.lo+b.binid*x.width AND (s.salary<x.lo+(b.binid+1)*x.width OR (b.binid=9 AND s.salary=x.hi))
GROUP BY b.binid ORDER BY b.binid
;

-- Question 4iii
CREATE VIEW q4iii(yearid, mindiff, maxdiff, avgdiff)
AS
  WITH annual AS (SELECT yearid, MIN(salary) AS mn, MAX(salary) AS mx, AVG(salary) AS av FROM salaries GROUP BY yearid) SELECT a.yearid, a.mn-b.mn, a.mx-b.mx, a.av-b.av FROM annual a JOIN annual b ON a.yearid=b.yearid+1 ORDER BY a.yearid
;

-- Question 4iv
CREATE VIEW q4iv(playerid, namefirst, namelast, salary, yearid)
AS
  SELECT p.playerid, p.namefirst, p.namelast, s.salary, s.yearid FROM salaries s JOIN people p ON s.playerid=p.playerid WHERE s.yearid IN (2000,2001) AND s.salary=(SELECT MAX(t.salary) FROM salaries t WHERE t.yearid=s.yearid)
;
-- Question 4v
CREATE VIEW q4v(team, diffAvg) AS
  SELECT a.teamid, MAX(s.salary)-MIN(s.salary) FROM allstarfull a JOIN salaries s ON a.playerid=s.playerid AND a.yearid=s.yearid WHERE a.yearid=2016 GROUP BY a.teamid
;

