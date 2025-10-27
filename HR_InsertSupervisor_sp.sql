USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/20/2025
-- Description:	Insert Supervisor ID_NUM into SUPERVIS_MAST for the ADP Integration 
-------------------------------------------------------
--Modification History:
--DATE:			WHO:		WHAT:
-------------------------------------------------------
--
--=============================================
 
CREATE   PROCEDURE [macu].[HR_InsertSupervisor] (@ID_NUM int)

AS

SET NOCOUNT ON;

DECLARE @USER_NAME varchar(513) = 'ITADMINSYS', @JOB_NAME varchar(30) = 'ADP Integration', @JOB_TIME datetime = GETDATE()

-- CHECK IF ID_NUM WAS PROVIDED
IF @ID_NUM IS NULL
	BEGIN 
	PRINT('ID_NUM NOT PROVIDED')
	RETURN -1 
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