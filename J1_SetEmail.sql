USE [TMSEPRD]
GO

/****** Object:  StoredProcedure [dbo].[J1_SetEmail]    Script Date: 9/29/2025 10:03:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


--- J1_SetEmail (Patch 3)
CREATE PROCEDURE [dbo].[J1_SetEmail] (@NameMasterAppID INT = NULL, @ID_NUM int NULL = NULL, @ADDR_CDE varchar(4) = NULL, @ContactType varchar(10) = NULL, @EMAIL varchar(1500) = NULL,
	@INSTITUTION_EMAIL char(1) = NULL, @NOTIFICATION_ENABLED char(1) = NULL,
	@START_DTE datetime NULL = NULL, @END_DTE datetime NULL = NULL, @DTE_CONFIRMED datetime NULL = NULL, 
	@AlternateContactTypeDefAppID INT = NULL, @AlternateContactVerificationStatus varchar(10) = NULL, @AlternateContactVerificationStatusDefAppID INT = NULL,
	@IsActive BIT = NULL, @IsPreferred BIT = NULL, 
	@UDEF_1A_1 char(1) NULL = NULL, @UDEF_1A_2 char(1) NULL = NULL, @UDEF_1A_3 char(1) NULL = NULL, @UDEF_2A_1 char(2) NULL = NULL, @UDEF_2A_2 char(2) NULL = NULL,
	@UDEF_3A_1 char(3) NULL = NULL, @UDEF_3A_2 char(3) NULL = NULL, @UDEF_5A_1 char(5) NULL = NULL, @UDEF_10A_1 char(10) NULL = NULL,
	@UDEF_11_2N_1 numeric(11,2) NULL = NULL, @UDEF_ID_1 int NULL = NULL, @UDEF_DTE datetime NULL = NULL,
	@USER_NAME varchar(513) NULL = NULL, @JOB_NAME varchar(63) NULL = NULL, @JOB_TIME datetime NULL = NULL)
AS
BEGIN
-------------------------------------------------------------------------------------------------------------------
--     File: DS_J1_SetEmail.sql
--     Desc: Looks at the parameters provided, and decides if the AlternateContactMethod row needs to be created or not. 
--			 Return Values: 1 (success) or -1 (failure)
--     Called by: 
--
--     Author: MHPenrod
--     Initial Version: 
--     Initial User Story: 
--     Date: 07/09/2020
---------------------------------------------------------------------------------------------------------------------------------------------------------------
--     Change History
--  Date:		Author:		Release/WI				Description:
----------------------------------------------------------------------------------------------------------------------------------------------------------------
--	02/28/2022	MHPenrod	Unknown					Corrected Update JOIN
--	06/15/2022	TRPrice		Unknown					Set IsPreferred from input value
--	03/01/2023 	TRPrice		Unknown					Allow addresses up to 1500 characters.
--	06/09/2023	TRPrice		Unknown					Remove insert to ADDRESS_HISTORY. Let the triggers handle that.
--	07/01/2025	TRPrice		2024.2.0.3/110324		Only process udef fields when at least one is not null.
---------------------------------------------------------------------------------------------------------------------------------------------------------------
DECLARE @PROCEDURE_PART VARCHAR(255), @INITIAL_TRAN_COUNT INT, @AddressMasterAppID INT;
SELECT @INITIAL_TRAN_COUNT = @@TRANCOUNT;
SET NOCOUNT ON;

BEGIN TRY
SET @PROCEDURE_PART = 'Initial Validations';

SET @PROCEDURE_PART = 'Initialization';
DECLARE @EMAIL_MASTER TABLE (
	AlternateContactMethodAppID INT NULL,
	ID_NUM INT NULL,
	NameMasterAppID INT NULL,
	ADDR_CDE varchar(4) NULL,
	ContactType varchar(10) NULL, 
	EMAIL varchar(1500) NULL,
	START_DTE datetime NULL,
	END_DTE datetime NULL, 
	DTE_CONFIRMED datetime NULL, 
	INSTITUTION_EMAIL char(1) NULL,
	NOTIFICATION_ENABLED char(1) NULL,
	AlternateContactTypeDefAppID INT NULL, 
	AlternateContactVerificationStatus varchar(30) NULL, 
	AlternateContactVerificationStatusDefAppID INT NULL,
	IsActive BIT NULL,
	IsPreferred BIT NULL, 
	UDEF_1A_1 CHAR(1) NULL,
	UDEF_1A_2 CHAR(1) NULL,
	UDEF_1A_3 CHAR(1) NULL,
	UDEF_2A_1 CHAR(2) NULL,
	UDEF_2A_2 CHAR(2) NULL,
	UDEF_3A_1 CHAR(3) NULL,
	UDEF_3A_2 CHAR(3) NULL,
	UDEF_5A_1 CHAR(5) NULL,
	UDEF_10A_1 CHAR(10) NULL,
	UDEF_11_2N_1 NUMERIC(11,2) NULL,
	UDEF_ID_1 INT NULL,
	UDEF_DTE DATETIME NULL,
	USER_NAME VARCHAR(513) NULL,
	JOB_NAME VARCHAR(30) NULL,
	JOB_TIME DATETIME NULL,
	IsEmail BIT NULL
	)

INSERT INTO @EMAIL_MASTER (ID_NUM, NameMasterAppID, ADDR_CDE, ContactType, EMAIL, INSTITUTION_EMAIL, NOTIFICATION_ENABLED, START_DTE, END_DTE, DTE_CONFIRMED, 
			AlternateContactTypeDefAppID, AlternateContactVerificationStatus, AlternateContactVerificationStatusDefAppID, IsActive, IsPreferred, 
			UDEF_1A_1, UDEF_1A_2, UDEF_1A_3, UDEF_2A_1, UDEF_2A_2, UDEF_3A_1, UDEF_3A_2, UDEF_5A_1, UDEF_10A_1, UDEF_11_2N_1, UDEF_ID_1, UDEF_DTE,
			USER_NAME, JOB_NAME, JOB_TIME)
	VALUES (@ID_NUM, @NameMasterAppID, @ADDR_CDE, @ContactType, @EMAIL, ISNULL(@INSTITUTION_EMAIL, 'N'), ISNULL(@NOTIFICATION_ENABLED, 'N'), @START_DTE, @END_DTE, @DTE_CONFIRMED, 
			@AlternateContactTypeDefAppID, @AlternateContactVerificationStatus, @AlternateContactVerificationStatusDefAppID, ISNULL(@IsActive, 1), ISNULL(@IsPreferred, 0), 
			@UDEF_1A_1, @UDEF_1A_2, @UDEF_1A_3, @UDEF_2A_1, @UDEF_2A_2, @UDEF_3A_1, @UDEF_3A_2, @UDEF_5A_1, @UDEF_10A_1, @UDEF_11_2N_1, @UDEF_ID_1, @UDEF_DTE,
			@USER_NAME, @JOB_NAME, @JOB_TIME);

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE NameMasterAppID IS NOT NULL AND ID_NUM IS NULL)
	BEGIN
	UPDATE EM
	   SET EM.ID_NUM = nm.ID_NUM
	  FROM @EMAIL_MASTER EM
	  JOIN NameMaster nm ON EM.NameMasterAppID = nm.APPID;
	END

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE NameMasterAppID IS NULL AND ID_NUM IS NOT NULL)
	BEGIN
	UPDATE EM
	   SET EM.NameMasterAppID = nm.APPID
	  FROM @EMAIL_MASTER EM
	  JOIN NameMaster nm ON EM.ID_NUM = nm.ID_NUM;
	END

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE ADDR_CDE IS NOT NULL AND ContactType IS NULL)
	BEGIN
	UPDATE EM
	   SET EM.ContactType = actd.ContactType
	  FROM @EMAIL_MASTER EM
	  JOIN AlternateContactTypeDef actd ON left(actd.ContactType, 4) = EM.ADDR_CDE;
	END

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE AlternateContactTypeDefAppID IS NULL AND (ContactType IS NOT NULL OR ADDR_CDE IS NOT NULL))
	BEGIN
	UPDATE EM
	   SET EM.AlternateContactTypeDefAppID = actd.APPID
	  FROM @EMAIL_MASTER EM
	  JOIN AlternateContactTypeDef actd ON EM.ContactType = actd.ContactType;
	END

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE AlternateContactTypeDefAppID IS NOT NULL AND ContactType IS NULL)
	BEGIN
	UPDATE EM
	   SET EM.ContactType = actd.ContactType
	  FROM @EMAIL_MASTER EM
	  JOIN AlternateContactTypeDef actd ON EM.AlternateContactTypeDefAppID = actd.AppID;
	END

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE AlternateContactVerificationStatusDefAppID IS NOT NULL AND AlternateContactVerificationStatus IS NULL)
	BEGIN
	UPDATE EM
	   SET EM.AlternateContactVerificationStatus = actd.InternalName
	  FROM @EMAIL_MASTER EM
	  JOIN AlternateContactVerificationStatusDef actd ON EM.AlternateContactVerificationStatusDefAppID = actd.AppID;
	END

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE AlternateContactVerificationStatusDefAppID IS NULL AND AlternateContactVerificationStatus IS NOT NULL)
	BEGIN
	UPDATE EM
	   SET EM.AlternateContactVerificationStatusDefAppID = actd.AppID
	  FROM @EMAIL_MASTER EM
	  JOIN AlternateContactVerificationStatusDef actd ON EM.AlternateContactVerificationStatus = actd.InternalName;
	END

IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE ADDR_CDE IS NULL AND (ContactType IS NOT NULL OR AlternateContactTypeDefAppID IS NOT NULL))
	BEGIN
	IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE ContactType IS NOT NULL)
		BEGIN
		UPDATE EM
		   SET EM.ADDR_CDE = LEFT(EM.ContactType, 4)
		  FROM @EMAIL_MASTER EM;
		END
	IF EXISTS (SELECT 1 FROM @EMAIL_MASTER WHERE AlternateContactTypeDefAppID IS NOT NULL)
		BEGIN
		UPDATE EM
		   SET EM.ADDR_CDE = left(actd.ContactType, 4), EM.ContactType = actd.ContactType
		  FROM @EMAIL_MASTER EM
		  JOIN AlternateContactTypeDef actd ON actd.AppID = EM.AlternateContactTypeDefAppID;
		END
	END

UPDATE EM
   SET EM.IsEmail = actd.IsEmail
  FROM @EMAIL_MASTER EM
  JOIN AlternateContactTypeDef actd ON actd.AppID = EM.AlternateContactTypeDefAppID;

BEGIN TRAN;

-- Make sure that the email address exists in AlternateContactMethod
IF NOT EXISTS (SELECT 1 FROM AlternateContactMethod acm JOIN @EMAIL_MASTER EM ON acm.ID_NUM = EM.ID_NUM AND acm.AlternateContactTypeDefAppID = EM.AlternateContactTypeDefAppID)
	BEGIN
	INSERT INTO AlternateContactMethod (NameMasterAppID, AlternateContact, AlternateContactTypeDefAppID, ID_NUM, ADDR_CDE,
				StartDate, EndDate, DateConfirmed, IsActive, IsPreferred, INSTITUTION_EMAIL, NOTIFICATION_ENABLED, AlternateContactVerificationStatusDefAppID,
				ChangeUser, ChangeJob, ChangeTime)
	SELECT nm.APPID, i.EMAIL, COALESCE(i.AlternateContactTypeDefAppID, actd.AppID), i.ID_NUM, LEFT(i.ContactType, 4),
			i.START_DTE, i.END_DTE, i.DTE_CONFIRMED, ISNULL(i.IsActive, 1), ISNULL(i.IsPreferred, 0), i.INSTITUTION_EMAIL, ISNULL(i.NOTIFICATION_ENABLED, 'N'), ISNULL(i.AlternateContactVerificationStatusDefAppID, -1),
			ISNULL(i.USER_NAME, 'SA'), ISNULL(i.JOB_NAME, 'J1_SetEmail'), ISNULL(i.JOB_TIME, CURRENT_TIMESTAMP)
		FROM @EMAIL_MASTER i
		JOIN NameMaster nm ON i.ID_NUM = nm.ID_NUM
		JOIN AlternateContactTypeDef actd ON i.AlternateContactTypeDefAppID = actd.AppID;
	END
ELSE
	BEGIN
	UPDATE AlternateContactMethod
		SET AlternateContactMethod.AlternateContact = i.EMAIL,
			AlternateContactMethod.AlternateContactTypeDefAppID = actd.AppID,
			AlternateContactMethod.ID_NUM = i.ID_NUM,
			AlternateContactMethod.ADDR_CDE = left(i.ContactType, 4),
			AlternateContactMethod.StartDate = i.START_DTE,
			AlternateContactMethod.EndDate = i.END_DTE,
			AlternateContactMethod.DateConfirmed = i.DTE_CONFIRMED,
			AlternateContactMethod.INSTITUTION_EMAIL = i.INSTITUTION_EMAIL,
			AlternateContactMethod.NOTIFICATION_ENABLED = i.NOTIFICATION_ENABLED,
			AlternateContactMethod.IsActive = i.IsActive,
			AlternateContactMethod.IsPreferred = i.IsPreferred,
			AlternateContactMethod.AlternateContactVerificationStatusDefAppID = ISNULL(i.AlternateContactVerificationStatusDefAppID, -1),
			AlternateContactMethod.ChangeUser = ISNULL(i.USER_NAME, 'SA'), 
			AlternateContactMethod.ChangeJob = ISNULL(i.JOB_NAME, 'Conv'),
			AlternateContactMethod.ChangeTime = ISNULL(i.JOB_TIME, CURRENT_TIMESTAMP)
		FROM AlternateContactMethod
		JOIN @EMAIL_MASTER i ON AlternateContactMethod.ID_NUM = i.ID_NUM -- AND AlternateContactMethod.ADDR_CDE = i.ContactType
							AND AlternateContactMethod.AlternateContactTypeDefAppID = i.AlternateContactTypeDefAppID
		JOIN AlternateContactTypeDef actd ON i.ContactType = actd.ContactType;
	END

-- Get AlternateContactMethod AppID
UPDATE EM
   SET EM.AlternateContactMethodAppID = acm.AppID
  FROM @EMAIL_MASTER em
  JOIN AlternateContactMethod acm ON acm.ID_NUM = EM.ID_NUM AND acm.ADDR_CDE = EM.ContactType;

-- Handle updated AlternateContactMethod_UDF columns
IF EXISTS (SELECT 1 FROM @EMAIL_MASTER i
			WHERE i.UDEF_1A_1 IS NOT NULL OR
				  i.UDEF_1A_2 IS NOT NULL OR
				  i.UDEF_1A_3 IS NOT NULL OR
				  i.UDEF_2A_1 IS NOT NULL OR
				  i.UDEF_2A_2 IS NOT NULL OR
				  i.UDEF_3A_1 IS NOT NULL OR
				  i.UDEF_3A_2 IS NOT NULL OR
				  i.UDEF_5A_1 IS NOT NULL OR
				  i.UDEF_10A_1 IS NOT NULL OR
				  i.UDEF_11_2N_1 IS NOT NULL OR
				  i.UDEF_ID_1 IS NOT NULL OR
				  i.UDEF_DTE IS NOT NULL) AND
	EXISTS (SELECT 1 FROM @EMAIL_MASTER i
			JOIN AlternateContactMethod_UDF d ON i.AlternateContactMethodAppID = d.APPID
			WHERE ISNULL(i.UDEF_1A_1, '') <> ISNULL(d.UDEF_1A_1, '') OR
				  ISNULL(i.UDEF_1A_2, '') <> ISNULL(d.UDEF_1A_2, '') OR
				  ISNULL(i.UDEF_1A_3, '') <> ISNULL(d.UDEF_1A_3, '') OR
				  ISNULL(i.UDEF_2A_1, '') <> ISNULL(d.UDEF_2A_1, '') OR
				  ISNULL(i.UDEF_2A_2, '') <> ISNULL(d.UDEF_2A_2, '') OR
				  ISNULL(i.UDEF_3A_1, '') <> ISNULL(d.UDEF_3A_1, '') OR
				  ISNULL(i.UDEF_3A_2, '') <> ISNULL(d.UDEF_3A_2, '') OR
				  ISNULL(i.UDEF_5A_1, '') <> ISNULL(d.UDEF_5A_1, '') OR
				  ISNULL(i.UDEF_10A_1, '') <> ISNULL(d.UDEF_10A_1, '') OR
				  ISNULL(i.UDEF_11_2N_1, 0) <> ISNULL(d.UDEF_11_2N_1, 0) OR
				  ISNULL(i.UDEF_ID_1, 0) <> ISNULL(d.UDEF_ID_1, 0) OR
				  ISNULL(i.UDEF_DTE, '1-1-1900') <> ISNULL(d.UDEF_DTE, '1-1-1900'))
	BEGIN
	-- There are UDEF changes to be saved
	-- Make sure that a UDF row exists
	IF NOT EXISTS (SELECT 1 FROM AlternateContactMethod_UDF u JOIN @EMAIL_MASTER EM ON u.AppID = EM.AlternateContactMethodAppID)
		BEGIN
		-- UDF row does not exist.  Create it with just the AppID.  The other columns will then be updated.
		INSERT INTO AlternateContactMethod_UDF (AppID) 
			SELECT AlternateContactMethodAppID FROM @EMAIL_MASTER;
		END

	-- Now update the UDF rows with all the UDEF column updates
	UPDATE AlternateContactMethod_UDF
	   SET AlternateContactMethod_UDF.UDEF_1A_1 = NULLIF(rtrim(i.UDEF_1A_1), ''),
		   AlternateContactMethod_UDF.UDEF_1A_2 = NULLIF(rtrim(i.UDEF_1A_2), ''),
		   AlternateContactMethod_UDF.UDEF_1A_3 = NULLIF(rtrim(i.UDEF_1A_3), ''),
		   AlternateContactMethod_UDF.UDEF_2A_1 = NULLIF(rtrim(i.UDEF_2A_1), ''),
		   AlternateContactMethod_UDF.UDEF_2A_2 = NULLIF(rtrim(i.UDEF_2A_2), ''),
		   AlternateContactMethod_UDF.UDEF_3A_1 = NULLIF(rtrim(i.UDEF_3A_1), ''),
		   AlternateContactMethod_UDF.UDEF_3A_2 = NULLIF(rtrim(i.UDEF_3A_2), ''),
		   AlternateContactMethod_UDF.UDEF_5A_1 = NULLIF(rtrim(i.UDEF_5A_1), ''),
		   AlternateContactMethod_UDF.UDEF_10A_1 = NULLIF(rtrim(i.UDEF_10A_1), ''),
		   AlternateContactMethod_UDF.UDEF_11_2N_1 = ISNULL(i.UDEF_11_2N_1, 0),
		   AlternateContactMethod_UDF.UDEF_ID_1 = NULLIF(i.UDEF_ID_1, 0),
		   AlternateContactMethod_UDF.UDEF_DTE = i.UDEF_DTE
	  FROM AlternateContactMethod_UDF
	  JOIN @EMAIL_MASTER i ON AlternateContactMethod_UDF.AppID = i.AlternateContactMethodAppID
	 WHERE ISNULL(i.UDEF_1A_1, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_1A_1, '') OR
		   ISNULL(i.UDEF_1A_2, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_1A_2, '') OR
		   ISNULL(i.UDEF_1A_3, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_1A_3, '') OR
		   ISNULL(i.UDEF_2A_1, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_2A_1, '') OR
		   ISNULL(i.UDEF_2A_2, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_2A_2, '') OR
		   ISNULL(i.UDEF_3A_1, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_3A_1, '') OR
		  ISNULL(i.UDEF_3A_2, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_3A_2, '') OR
		   ISNULL(i.UDEF_5A_1, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_5A_1, '') OR
		   ISNULL(i.UDEF_10A_1, '') <> ISNULL(AlternateContactMethod_UDF.UDEF_10A_1, '') OR
		   ISNULL(i.UDEF_11_2N_1, 0) <> ISNULL(AlternateContactMethod_UDF.UDEF_11_2N_1, 0) OR
		   ISNULL(i.UDEF_ID_1, 0) <> ISNULL(AlternateContactMethod_UDF.UDEF_ID_1, 0) OR
		   ISNULL(i.UDEF_DTE, '1-1-1900') <> ISNULL(AlternateContactMethod_UDF.UDEF_DTE, '1-1-1900');
	END

SET NOCOUNT OFF;
COMMIT TRAN;
RETURN 1;
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > @INITIAL_TRAN_COUNT  ROLLBACK TRANSACTION;
	DECLARE @sev int, @PROCNAME sysname, @DBNAME sysname, @ERRNO INT, @ERRMSG VARCHAR(300);
	DECLARE @ERROR_SEVERITY_NO varchar(10), @ERROR_LINE_NO INT, @ERROR_STATE_NO INT;
	SET @ERRNO = Error_Number();
	SET @PROCNAME = OBJECT_NAME(@@PROCID);
	SET @DBNAME = DB_NAME();
	SET @ERROR_SEVERITY_NO = Error_Severity();
	SET @ERROR_LINE_NO = Error_Line();
	SET @ERROR_STATE_NO = Error_State();
	SET @sev = Error_Severity();
	DECLARE @cr char(2) = CHAR(13) + CHAR(10);
	IF @ERRMSG IS NOT NULL
		BEGIN
		SELECT @ERRMSG = @ERRMSG + @cr + 'Error(' + ISNULL(Cast(Error_Number() AS varchar(10)),'Undefined') + '): ' + ISNULL(Error_Message(),'Undefined error message') + @cr
			+ ' Severity: ' + IsNull(Cast(Error_Severity()as varchar(10)),'UNK') + @cr
			+ ' State:    ' + IsNull(Cast(Error_State() as varchar(10)),'UNK') + @cr
			+ ' Procedure: ' + IsNull(Error_Procedure(),'None.') + @cr
			+' Line #:    ' + IsNull(Cast(Error_Line() as varchar(10)),'UNK');
		END
	ELSE       
		BEGIN
		SELECT @ERRMSG = 'Error(' + ISNULL(Cast(Error_Number() AS varchar(10)),'Undefined') + '): ' + ISNULL(Error_Message(),'Undefined error message') + @cr
			+ ' Severity: ' + IsNull(Cast(Error_Severity()as varchar(10)),'UNK') + @cr
			+ ' State:    ' + IsNull(Cast(Error_State() as varchar(10)),'UNK') + @cr
			+ ' Procedure: ' + IsNull(Error_Procedure(),'None.') + @cr
			+' Line #:    ' + IsNull(Cast(Error_Line() as varchar(10)),'UNK');
		END
	RAISERROR( @errmsg, @sev, 2 );
	EXECUTE ERROR_LOG$CATCH @PROCNAME, @PROCEDURE_PART, @ERRNO, @ERRMSG, @DBNAME, @ERROR_SEVERITY_NO, @ERROR_LINE_NO, @ERROR_STATE_NO;
	RETURN -1;
END CATCH;
END
GO

