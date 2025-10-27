USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/06/2025
-- Description:	Insert Employee Information for the ADP Integration 
-------------------------------------------------------
--Modification History:
--DATE:			WHO:		WHAT:
-------------------------------------------------------
--
--=============================================
 
CREATE   PROCEDURE [macu].[HR_InsertEmployee] (@ID_NUM int NULL = NULL, @StartDate datetime, @FullPart char(1), @Category varchar(20), @Position varchar(30), @GRP varchar(20), @SubGRP varchar(20), @Super int, @USER_NAME varchar(513), @JOB_NAME varchar(30), @JOB_TIME datetime)

AS

SET NOCOUNT ON;

DECLARE @GOID int
SET @GOID = (SELECT TOP(1) GOID FROM GlobalObject ORDER BY GOID ASC)

DECLARE @Status char(1) = 'P'
IF @Category in ('Term','Adjunct')
	SET @Status = 'A'

DECLARE @FullStart datetime = NULL
IF @FullPart = 'F'
	SET @FullStart = @StartDate

-- CHECK IF ID_NUM WAS PROVIDED
IF @ID_NUM IS NOT NULL
	BEGIN
		-- CHECK IF A EMPLOYEE MASTER RECORD ALREADY EXISTS FOR THIS ID_NUM
		-- TODO:  
		IF EXISTS (SELECT 1 FROM [dbo].EMPL_MAST WHERE ID_NUM = @ID_NUM)
			BEGIN 
			PRINT('EMPLOYEE RECORD ALREADY EXISTS FOR THIS USER')
			RETURN -1 --Change this to 1 when updated
			END

		-- IF EMPLOYEE MASTER RECORD DOESN'T EXIST, CREATE RECORD
		IF NOT EXISTS (SELECT 1 FROM [dbo].EMPL_MAST WHERE ID_NUM = @ID_NUM)
			BEGIN

			-- CHECK IF ID_NUM EXISTS IN NameMaster
			IF EXISTS (SELECT 1 FROM [dbo].NameMaster WHERE ID_NUM = @ID_NUM)
				BEGIN
					
				-- Check if Position Exists in 
				IF @Position NOT IN (SELECT POS_TITLE FROM ORG_POS_MAST WHERE POS_TITLE = @Position and ACTIVE = 'A')
					BEGIN
					PRINT('Position does not exist')
					RETURN -1
					END



				BEGIN TRANSACTION;

				BEGIN TRY
					
					INSERT INTO GlobalObject (GOID, GOTID, OwnerPrincipalID, ChangeUser, ChangeJob, ChangeTime)
					VALUES (@GOID - 1, -49, -1, @USER_NAME, @JOB_NAME, @JOB_TIME)

					INSERT INTO EMPL_MAST (ID_NUM, ACT_INACT_STS, FULLPART_STS, FULLTIME_START_DTE, GRP_CDE, SUBGRP_CDE, FORMER_EMP, ORIG_HIRE_DTE, GOID, ADDRESS_CDE, [USER_NAME], JOB_NAME, JOB_TIME)
					VALUES (@ID_NUM, 'A', @FullPart, @FullStart, @GRP, @SubGRP, 'N', @StartDate, @GOID - 1, '*LHP', @USER_NAME, @JOB_NAME, @JOB_TIME)

					INSERT INTO IND_POS_HIST (ID_NUM, ORG_POS, POS_SEQ, POS_CLASS, POS_CATEGORY, POS_STS, POS_TITLE, POS_DESC, POS_START_DTE, SUPER_ID_NUM, POS_TYPE, EMP_DEPT_ID, [USER_NAME], JOB_NAME, JOB_TIME)
					SELECT
						@ID_NUM,
						ORG_POS,
						1,
						POS_CLASS,
						POS_CATEGORY,
						@Status,
						POS_TITLE,
						ORG_POS_DESC,
						@StartDate,
						@Super,
						POS_TYPE,
						EMP_DEPT_ID,
						@USER_NAME,
						@JOB_NAME,
						@JOB_TIME
					FROM
						ORG_POS_MAST
					WHERE
						POS_TITLE = @Position
						and
						ACTIVE = 'A'

				END TRY

				-- TODO: ADD ANY NECESSARY ERROR LOGGING
				BEGIN CATCH

					-- ROLLBACK THE TRANSACTION
					IF @@TRANCOUNT > 0
						BEGIN
						ROLLBACK TRANSACTION;
						END

					-- KILL THE PROCESS
					RETURN -1

				END CATCH

				-- COMMIT THE TRANSACTION
				IF @@TRANCOUNT > 0
					BEGIN
					COMMIT TRANSACTION;
					RETURN 1
					END

				END

			IF NOT EXISTS (SELECT 1 FROM [dbo].NameMaster WHERE ID_NUM = @ID_NUM)
				BEGIN
				PRINT('ID_NUM DOES NOT EXIST IN NameMaster')
				RETURN -1
				END

			END

	END


IF @ID_NUM IS NULL
	BEGIN
	PRINT('ID_NUM NOT PROVIDED')
	RETURN -1
	END


GO