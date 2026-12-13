/* 
Routine 11 - Display active user sessions
PURPOSE      : List active user sessions with session ID, login name, database context and connection time.
DATABASE     : RentalLab
DEPENDENCIES : Routine_01.sql
ASSUMPTIONS  : sys.dm_exec_sessions is the system view used.
EXPECTED     : At least your own session (login = your account, database = RentalLab). More rows appear if other connections are open.
CLEANUP      : None
*/
USE RentalLab;
GO

SELECT  session_id,
        login_name,
        DB_NAME(database_id) AS DatabaseContext,
        login_time           AS ConnectionTime
FROM    sys.dm_exec_sessions
WHERE   is_user_process = 1
ORDER BY login_time;
GO