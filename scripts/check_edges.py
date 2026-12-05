"""Independent fixtures; run only in remote CI, leaving official tests intact."""
import sqlite3
from pathlib import Path
c = sqlite3.connect(":memory:")
c.executescript("""
CREATE TABLE people(playerid TEXT, namefirst TEXT, namelast TEXT, birthyear INT, weight INT, height INT);
CREATE TABLE pitching(era REAL);
CREATE TABLE halloffame(playerid TEXT, yearid INT, inducted TEXT);
CREATE TABLE collegeplaying(playerid TEXT, schoolid TEXT, yearid INT);
CREATE TABLE schools(schoolid TEXT, schoolstate TEXT);
CREATE TABLE batting(playerid TEXT, yearid INT, ab INT, h INT, h2b INT, h3b INT, hr INT);
CREATE TABLE salaries(playerid TEXT, yearid INT, teamid TEXT, salary REAL);
CREATE TABLE allstarfull(playerid TEXT, yearid INT, teamid TEXT);
CREATE TABLE binids(binid INT);
INSERT INTO pitching VALUES (3.5),(9.0),(NULL);
INSERT INTO people VALUES ('mayswi01','Willie','Mays',1931,180,71),('a','A A','Ace',2000,301,NULL),('b','Bee','B',2000,300,NULL),('c','Cee','C',2001,100,70);
INSERT INTO halloffame VALUES ('a',2020,'Y'),('b',2020,'Y'),('c',2021,'N');
INSERT INTO collegeplaying VALUES ('a','ca',2010),('a','ca',2011);
INSERT INTO schools VALUES ('ca','CA');
INSERT INTO batting VALUES ('mayswi01',2000,100,30,10,0,0),('a',2000,30,30,0,0,0),('a',2001,30,30,0,0,0),('b',2000,100,20,0,0,0),('b',2001,100,100,0,0,0),('c',2000,50,50,0,0,0);
INSERT INTO salaries VALUES ('a',2000,'X',100),('b',2000,'X',100),('c',2000,'X',20),('a',2001,'X',200),('b',2001,'X',200),('c',2001,'X',40),('a',2016,'X',0),('b',2016,'Y',100),('c',2016,'X',10);
INSERT INTO allstarfull VALUES ('a',2016,'Z'),('b',2016,'Z'),('c',2016,'W');
""")
c.executemany('INSERT INTO binids VALUES (?)', [(i,) for i in range(10)])
c.executescript(Path('proj1.sql').read_text())
def rows(name): return c.execute('SELECT * FROM '+name).fetchall()
checks=0
def check(condition):
    global checks
    assert condition
    checks+=1
check(rows('q0')==[(9.0,)])
check(rows('q1i')==[('A A','Ace',2000)])
check(rows('q1ii')==[('A A','Ace',2000)])
check((2000,None,2) in rows('q1iii'))
check(rows('q1iv')==[(1931,71.0,1)])
check([r[2] for r in rows('q2i')]==['a','b'])
check(len(rows('q2ii'))==2)
check(rows('q2iii')==[('b','Bee','B',None),('a','A A','Ace','ca')])
check([r[0] for r in rows('q3i')]==['b','mayswi01','b'])
check([(r[0],r[3]) for r in rows('q3ii')]==[('a',1.0),('b',0.6),('mayswi01',0.4)])
check(sorted((r[0],r[2]) for r in rows('q3iii'))==[('A A',1.0),('Bee',0.6)])
hist=rows('q4ii')
check(len(hist)==10 and [r[3] for r in hist]==[1,1,0,0,0,0,0,0,0,1])
check(hist[-1][2]==100.0)
year, mn, mx, av = rows('q4iii')[0]
check((year,mn,mx)==(2001,20.0,100.0) and abs(av-220/3)<1e-10)
check(len(rows('q4iv'))==4)
check(sorted(rows('q4v'))==[('W',0.0),('Z',100.0)])
# All equal salaries still populate all ten bins; max belongs to bin 9.
c.execute('UPDATE salaries SET salary=42 WHERE yearid=2016')
check([r[3] for r in rows('q4ii')]==[0]*9+[3])
# The comparison threshold must come from live data, not a hardcoded constant.
c.execute("UPDATE batting SET h=90 WHERE playerid='mayswi01'")
check(rows('q3iii')==[])
print(f'PASS {checks} independent SQL boundary assertions')
