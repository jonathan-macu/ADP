USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/06/2025
-- Description:	Insert FACULTY Information for the ADP Integration 
-------------------------------------------------------
--Modification History:
--DATE:			WHO:		WHAT:
-------------------------------------------------------
--
--=============================================
 
CREATE   PROCEDURE [macu].[HR_InsertFaculty] (@ID_NUM int NULL = NULL, @Position varchar(20), @USER_NAME varchar(513), @JOB_NAME varchar(30), @JOB_TIME datetime)

AS

SET NOCOUNT ON;

DECLARE @INSTRCTR_TYPE char(1)
SET @INSTRCTR_TYPE = (CASE WHEN @Position like '%Adjunct%' THEN 'A' ELSE 'F' END)

-- CHECK IF ID_NUM WAS PROVIDED
IF @ID_NUM IS NOT NULL
	BEGIN
		-- CHECK IF A FACULTY MASTER RECORD ALREADY EXISTS FOR THIS ID_NUM
		-- TODO:  
		IF EXISTS (SELECT 1 FROM [dbo].FACULTY_MASTER WHERE ID_NUM = @ID_NUM)
			BEGIN 
			PRINT('FACULTY RECORD ALREADY EXISTS FOR THIS USER')
			RETURN -1 --Change this to 1 when updated
			END

		-- IF FACULTY MASTER RECORD DOESN'T EXIST, CREATE RECORD
		IF NOT EXISTS (SELECT 1 FROM [dbo].FACULTY_MASTER WHERE ID_NUM = @ID_NUM)
			BEGIN

			-- CHECK IF ID_NUM EXISTS IN NameMaster
			IF EXISTS (SELECT 1 FROM [dbo].NameMaster WHERE ID_NUM = @ID_NUM)
				BEGIN

				BEGIN TRANSACTION;

				BEGIN TRY
					
					INSERT INTO FACULTY_MASTER (ID_NUM, INSTRCTR_TYPE, ACTIVE, [USER_NAME], JOB_NAME, JOB_TIME)
					VALUES (@ID_NUM, @INSTRCTR_TYPE, 'Y', @USER_NAME, @JOB_NAME, @JOB_TIME)

					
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