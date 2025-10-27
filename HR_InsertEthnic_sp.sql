USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/06/2025
-- Description:	Insert Ethnic Information for the ADP Integration 
-------------------------------------------------------
--Modification History:
--DATE:			WHO:		WHAT:
-------------------------------------------------------
--
--=============================================
 
CREATE   PROCEDURE [macu].[HR_InsertEthnic] (@ID_NUM int NULL = NULL, @Race nvarchar(20), @USER_NAME varchar(513), @JOB_NAME varchar(30), @JOB_TIME datetime)

AS

SET NOCOUNT ON;

DECLARE @RaceVal int
DECLARE @Ethnicity int
SELECT @RaceVal = IPEDS_REPORT_VALUE FROM IPEDS_ETHNIC_RACE_VAL_DEF WHERE VALUE_DESCRIPTION like '%' + @Race + '%'

IF @RaceVal IS NULL
	BEGIN
	PRINT('Invalid Race')
	RETURN -1
	END

-- If the Race is "Hispanic" (3) then Ethnicity is set to "Hispanic" (-1) otherwise it is set to "Not Hispanic" (-2)
SET @Ethnicity = (CASE WHEN @RaceVal = 3 THEN -1 ELSE -2 END)

-- CHECK IF ID_NUM WAS PROVIDED
IF @ID_NUM IS NOT NULL
	BEGIN
		-- CHECK IF A ETHNIC RACE REPORT RECORD ALREADY EXISTS FOR THIS ID_NUM
		-- TODO: UPDATE EXISTING RECORD AND ADD RECORD TO BIOGRAPHY HISTORY 
		IF EXISTS (SELECT 1 FROM [dbo].ETHNIC_RACE_REPORT WHERE ID_NUM = @ID_NUM)
			BEGIN 
			PRINT('BIOGRAPHY ALREADY EXISTS FOR THIS USER')
			RETURN -1 --Change this to 1 when updated
			END

		-- IF BIOGRAPHY MASTER RECORD DOESN'T EXIST, CREATE RECORD
		IF NOT EXISTS (SELECT 1 FROM [dbo].ETHNIC_RACE_REPORT WHERE ID_NUM = @ID_NUM)
			BEGIN

			-- CHECK IF ID_NUM EXISTS IN NameMaster
			IF EXISTS (SELECT 1 FROM [dbo].NameMaster WHERE ID_NUM = @ID_NUM)
				BEGIN TRANSACTION;

				BEGIN TRY
					
					INSERT INTO [dbo].ETHNIC_RACE_REPORT (ID_NUM, SEQ_NUM, REPORT_DATE, REPORT_TYPE, IPEDS_REPORT_VALUE, ELIGIBLE_NONCITIZEN, [USER_NAME], JOB_NAME, JOB_TIME)
					VALUES (@ID_NUM, 1, GETDATE(), 'S', @RaceVal, 0, @USER_NAME, @JOB_NAME, @JOB_TIME)

					INSERT INTO [dbo].ETHNIC_REPORT_DTL (ID_NUM, SEQ_NUM, ETHNIC_RPT_DEF_NUM, [USER_NAME], JOB_NAME, JOB_TIME)
					VALUES (@ID_NUM, 1, @Ethnicity, @USER_NAME, @JOB_NAME, @JOB_TIME)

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