USE [TMSEPRD]
GO

/****** Object:  StoredProcedure [dbo].[J1_SetPhone]    Script Date: 9/29/2025 10:03:25 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[J1_SetPhone] (
	@NamePhoneMasterAppID int NULL = NULL, @NameMasterAppID INT = NULL, @ID_NUM int NULL = NULL, @ADDR_CDE char(4) = NULL, 
	@PhoneType varchar(10) = NULL, @PhoneTypeDefAppID INT = NULL, 
	@PHONE varchar(30) = NULL, @EXTENSION INT = NULL, @PHONE_PRIVATE varchar(1) = NULL, @PHONE_STS varchar(1) = NULL, 
	@MOBILE_PHONE varchar(30) = NULL, @MOBILE_PHONE_PRIVA varchar(1) = NULL, @MOBILE_PHONE_STS varchar(1) = NULL,
	@DATA_PHONE varchar(30) = NULL, @DATA_PHONE_STS varchar(1) = NULL, @FAX_PHONE varchar(30) = NULL, @FAX_PHONE_STS varchar(1) = NULL,
	@DTE_CONFIRMED DATETIME = NULL, @START_DTE DATETIME = NULL, @END_DTE DATETIME = NULL, @COUNTRY char(3) NULL = NULL, @CountryDefinitionAppID INT = NULL,
	@USER_NAME varchar(513) NULL = NULL, @JOB_NAME varchar(63) NULL = NULL, @JOB_TIME datetime NULL = NULL,
	@NameAddressMasterAppID int NULL = NULL, @PhoneMaskDefAppID int NULL = NULL, @SMSCapable BIT NULL = NULL, 
	@PhoneCarrierDefAppID int NULL = NULL, @PhoneContactName varchar(45) NULL = NULL,
	@PhoneVerificationStatusDefAppID int NULL = NULL)
AS

/*-----------------------------------------------------------------------------------------------------------------------------------------------------------
--     File: 001_DS_54184_J1_SetPhone.sql
--     Desc: Looks at the parameters provided, and decides if the PhoneMaster row needs to be created or not. Associates the phone with the NameMaster person. 
--		Note: Return Values: 1 (success) or -1 (failure)		 
--
--     Called by: 
--
--     Author: Mike Penrod
--     Initial Version: J1 2020.2
--     Initial User Story: 
--     Date: 2020.07.09
-------------------------------------------------------------------------------------------------------------------------------------------------------------
--     Change History
--  Date:		Author:		Release/US			Description:
-------------------------------------------------------------------------------------------------------------------------------------------------------------
--  2021.11.01	M Penrod	2021.2				Updated for Country issues 
--  2022.11.11	T Price		2022.2/47107		Remove logic that sets NameAddressMasterAppId if the parameter is NULL to the address having a code matching @PhoneType,
--												because was not allowing those NamePhoneMaster rows to unset the associated address.
--  2023.07.06	T Price		2023.1.0.1/54184	Do not delete PhoneMaster if referenced by InteractionPhoneNumberDefinition.
--  2024.03.28	T Price		2023.3/58513		Set ChangeUser/ChangeJob/ChangeTime columns on all inserts and updates.
--  2024.10.02	T Price		2024.1/71310		For comparing EXTENSIONs, use -1 for NULL instead of empty string or 0, because the procedure fails is two rows
--                                              have the same phone number, but one has EXTENSION NULL and the other EXTENSION 0.
--  2024.12.11  T Price     2024.2/77621        Call this stored procedure again to handle Data and Fax phone numbers.
--  2025.02.20  T Price     2024.2/71795        Fix issues setting and unsetting NamePhoneMaster.NameAddressMasterAppID column.
-------------------------------------------------------------------------------------------------------------------------------------------------------------*/
BEGIN


DECLARE @PROCEDURE_PART VARCHAR(255), @AddressMasterAppID INT;
SET NOCOUNT ON;

BEGIN TRY
SET @PROCEDURE_PART = 'Initial Validations';

SET @PROCEDURE_PART = 'Initialization';
DECLARE @PHONE_MASTER TABLE (
	NamePhoneMasterAppID INT NULL,
	ID_NUM INT NULL,
	NameMasterAppID INT NULL,
	ADDR_CDE varchar(4),
	PhoneType varchar(10),
	PhoneTypeDefAppID INT null,
	PHONE varchar(30) NULL, 
	EXTENSION INT NULL, 
	PHONE_PRIVATE varchar(1) NULL, 
	PHONE_STS varchar(1) NULL, 
	MOBILE_PHONE varchar(30) NULL, 
	MOBILE_PHONE_PRIVA varchar(1) NULL, 
	MOBILE_PHONE_STS varchar(1) NULL,
	DATA_PHONE varchar(30) NULL, 
	DATA_PHONE_STS varchar(1) NULL, 
	FAX_PHONE varchar(30) NULL, 
	FAX_PHONE_STS varchar(1) NULL,
	DTE_CONFIRMED DATETIME NULL, 
	START_DTE DATETIME NULL, 
	END_DTE DATETIME NULL,
	COUNTRY char(3) NULL, 
	CountryDefinitionAppID INT NULL,
	NameAddressMasterAppID int NULL,
	PhoneMaskDefAppID int NULL,
	SMSCapable BIT NOT NULL, 
	PhoneCarrierDefAppID int NULL,
	PhoneContactName varchar(45) NULL,
	USER_NAME VARCHAR(513) NULL,
	JOB_NAME VARCHAR(30) NULL,
	JOB_TIME DATETIME NULL,
	OldPhoneMasterAppID INT NULL,
	PhoneVerificationStatusDefAppID INT NULL
	)

INSERT INTO @PHONE_MASTER (NamePhoneMasterAppID, NameMasterAppID, ID_NUM, ADDR_CDE, PhoneType, PhoneTypeDefAppID, PHONE, EXTENSION, PHONE_PRIVATE, PHONE_STS, 
	MOBILE_PHONE, MOBILE_PHONE_PRIVA, MOBILE_PHONE_STS,
	DATA_PHONE, DATA_PHONE_STS, FAX_PHONE, FAX_PHONE_STS, DTE_CONFIRMED, START_DTE, END_DTE, COUNTRY, CountryDefinitionAppID, PhoneVerificationStatusDefAppID,
	USER_NAME, JOB_NAME, JOB_TIME, 
	NameAddressMasterAppID, PhoneMaskDefAppID, SMSCapable, PhoneCarrierDefAppID, PhoneContactName)
	VALUES (@NamePhoneMasterAppID, @NameMasterAppID, @ID_NUM, @ADDR_CDE, @PhoneType, @PhoneTypeDefAppID, dbo.FN_NUMBERS_ONLY(@PHONE, 30), @EXTENSION, ISNULL(@PHONE_PRIVATE, 'N'), @PHONE_STS, 
			dbo.FN_NUMBERS_ONLY(@MOBILE_PHONE, 30), @MOBILE_PHONE_PRIVA, @MOBILE_PHONE_STS,
			dbo.FN_NUMBERS_ONLY(@DATA_PHONE, 30), @DATA_PHONE_STS, dbo.FN_NUMBERS_ONLY(@FAX_PHONE, 30), @FAX_PHONE_STS, @DTE_CONFIRMED, @START_DTE, @END_DTE, @COUNTRY, @CountryDefinitionAppID, ISNULL(@PhoneVerificationStatusDefAppID, -1),
			@USER_NAME, @JOB_NAME, @JOB_TIME,
			@NameAddressMasterAppID, @PhoneMaskDefAppID, ISNULL(@SMSCapable, 0), @PhoneCarrierDefAppID, @PhoneContactName
			);

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE NamePhoneMasterAppID IS NOT NULL AND (ID_NUM IS NULL OR PhoneType IS NULL OR NameMasterAppID IS NULL))
	BEGIN
	UPDATE PM
	   SET PM.ID_NUM = nm.ID_NUM,
	       PM.PhoneTypeDefAppID = npm.PhoneTypeDefAppID,
		   PM.PhoneType = ptd.PhoneType
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].NamePhoneMaster npm ON PM.NamePhoneMasterAppID = npm.AppID
	  JOIN [dbo].NameMaster nm ON npm.NameMasterAppID = nm.APPID
	  JOIN [dbo].PhoneTypeDef ptd ON npm.PhoneTypeDefAppID = ptd.AppID;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE NameMasterAppID IS NOT NULL AND ID_NUM IS NULL)
	BEGIN
	UPDATE PM
	   SET PM.ID_NUM = nm.ID_NUM
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].NameMaster nm ON PM.NameMasterAppID = nm.APPID;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE NameMasterAppID IS NULL AND ID_NUM IS NOT NULL)
	BEGIN
	UPDATE PM
	   SET PM.NameMasterAppID = nm.APPID
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].NameMaster nm ON PM.ID_NUM = nm.ID_NUM;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE ADDR_CDE IS NOT NULL AND PhoneType IS NULL)
	BEGIN
	UPDATE PM
	   SET PM.PhoneType = PM.ADDR_CDE
	  FROM @PHONE_MASTER PM;
	SET @PhoneType = @ADDR_CDE;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE ADDR_CDE IS NULL AND PhoneType IS NOT NULL)
	BEGIN
	UPDATE PM
	   SET PM.ADDR_CDE = LEFT(PM.PhoneType, 4)
	  FROM @PHONE_MASTER PM;
	SET @ADDR_CDE = LEFT(@PhoneType, 4);
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE PhoneType IS NULL AND PhoneTypeDefAppID IS NOT NULL)
	BEGIN
	UPDATE PM
	   SET PM.PhoneType = ptd.PhoneType
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].PhoneTypeDef ptd ON pm.PhoneTypeDefAppID = ptd.AppID;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE PhoneType IS NOT NULL AND PhoneTypeDefAppID IS NULL)
	BEGIN
	UPDATE PM
	   SET PM.PhoneTypeDefAppID = ptd.AppID
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].PhoneTypeDef ptd ON pm.PhoneType = ptd.PhoneType;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE NamePhoneMasterAppID IS NULL AND (ID_NUM IS NOT NULL AND (PhoneType IS NOT NULL OR PhoneTypeDefAppID IS NOT NULL)))
	AND EXISTS (SELECT 1 FROM [dbo].NamePhoneMaster npm
				JOIN [dbo].NameMaster nm ON npm.NameMasterAppID = nm.APPID
				JOIN [dbo].PhoneTypeDef ptd ON npm.PhoneTypeDefAppID = ptd.AppID
				JOIN @PHONE_MASTER PM ON nm.ID_NUM = PM.ID_NUM AND (ptd.PhoneType = PM.PhoneType OR ptd.AppID = PM.PhoneTypeDefAppID))
	BEGIN
	UPDATE PM
	   SET PM.NamePhoneMasterAppID = npm.AppID
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].NameMaster nm ON PM.ID_NUM = nm.ID_NUM 
	  JOIN [dbo].PhoneTypeDef ptd ON ptd.PhoneType = @PhoneType
	  JOIN [dbo].NamePhoneMaster npm ON nm.APPID = npm.NameMasterAppID AND npm.PhoneTypeDefAppID = ptd.AppID;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE NameAddressMasterAppID IS NULL)
	AND EXISTS (SELECT 1 FROM [dbo].NamePhoneMaster npm
				JOIN @PHONE_MASTER PM ON npm.AppID = PM.NamePhoneMasterAppID)
	BEGIN
	UPDATE PM
	   SET PM.NameAddressMasterAppID = npm.NameAddressMasterAppID
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].NamePhoneMaster npm ON npm.AppID = PM.NamePhoneMasterAppID;
	END

-- If the input @NamePhoneMasterAppID is not null, and the input @NameAddressMasterAppID is null, force the new NameAddressMasterAppID to null.
IF @NamePhoneMasterAppID IS NOT NULL AND @NameAddressMasterAppID IS NULL
	BEGIN
	UPDATE PM
	   SET PM.NameAddressMasterAppID = NULL
	  FROM @PHONE_MASTER PM
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE COUNTRY IS NULL AND CountryDefinitionAppID IS NOT NULL)
	BEGIN
	UPDATE PM
	   SET PM.COUNTRY = cd.ISO2LetterCode
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].CountryDefinition cd ON cd.APPID = PM.CountryDefinitionAppID;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE COUNTRY IS NOT NULL AND CountryDefinitionAppID IS NULL)
	BEGIN
	UPDATE PM
	   SET PM.CountryDefinitionAppID = cd.APPID
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].CountryDefinition cd ON cd.ISO2LetterCode = PM.COUNTRY;
	SELECT @CountryDefinitionAppID = CountryDefinitionAppID FROM @PHONE_MASTER;
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE NamePhoneMasterAppID IS NOT NULL)
	BEGIN
	UPDATE PM
	   SET PM.OldPhoneMasterAppID = npm.PhoneMasterAppID
	  FROM @PHONE_MASTER PM
	  JOIN [dbo].NamePhoneMaster npm ON PM.NamePhoneMasterAppID = npm.AppID;
	END

SET @PROCEDURE_PART = 'Processing';

-- Handle updated Phone columns
-- If updating the actual phone columns, check if the new phone data already exists in PhoneMaster.
--		If so, then update NamePhoneMaster to use the correct PhoneMaster AppID
--		If not, Check if the PhoneMaster row is used by any other NamePhoneMaster row(s).
--			If so, then create a new PhoneMaster row, and update the NamePhoneMaster AppID to match the new row.
--			If not, then simply update the existing PhoneMaster row data.
IF EXISTS (SELECT 1 FROM @PHONE_MASTER i
		WHERE i.PHONE IS NOT NULL 
		   OR i.EXTENSION IS NOT NULL)
	BEGIN
	-- There are rows that the user has updated the PhoneMaster key columns
	-- Check to see if the new phone column values already exist as a PhoneMaster row
	IF NOT EXISTS (SELECT 1 FROM [dbo].PhoneMaster p CROSS JOIN @PHONE_MASTER PM
			WHERE ISNULL(p.PHONE, '0') = ISNULL(PM.PHONE, '0') 
			AND ISNULL(p.EXTENSION, -1) = ISNULL(PM.EXTENSION, -1))
		BEGIN
		DECLARE @countNamePhones int, @countInteractionPhones int;
		SELECT @countNamePhones = COUNT(*) 
			FROM [dbo].NamePhoneMaster npm
			JOIN @PHONE_MASTER PM ON npm.PhoneMasterAppID = PM.OldPhoneMasterAppID
			WHERE npm.AppID <> PM.NamePhoneMasterAppID;
		SELECT @countInteractionPhones = COUNT(*) 
			FROM [dbo].InteractionPhoneNumberDefinition ipnd
			JOIN @PHONE_MASTER PM ON ipnd.PhoneMasterAppID = PM.OldPhoneMasterAppID;

		-- Check if the old phone number is used by any other NamePhoneMaster or InteractionPhoneNumberDefinition rows.
		-- If not, update the PhoneMaster row. If so, insert new row.
		IF (@countNamePhones + @countInteractionPhones <> 0 AND
			EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE OldPhoneMasterAppID IS NOT NULL)) OR
			EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE OldPhoneMasterAppID IS NULL)
			BEGIN
			INSERT INTO PhoneMaster (PHONE, EXTENSION, PhoneMaskDefAppID, CountryDefinitionAppID, ChangeUser, ChangeJob, ChangeTime)
				SELECT i.PHONE, i.EXTENSION, 
						CASE WHEN i.PhoneMaskDefAppID IS NOT NULL THEN i.PhoneMaskDefAppID ELSE
							CASE WHEN i.EXTENSION IS NOT NULL THEN
								CASE DATALENGTH(CONVERT(varchar(30), i.PHONE)) WHEN 7 THEN -3
															WHEN 10 THEN -4
															ELSE -3 END
								ELSE
								CASE DATALENGTH(CONVERT(varchar(30), i.PHONE)) WHEN 7 THEN -1
															WHEN 10 THEN -2
															ELSE -1 END
								END
							END,
						cd.AppID,
						ISNULL(i.USER_NAME, suser_sname()), ISNULL(i.JOB_NAME, 'J1_SetPhone'), ISNULL(i.JOB_TIME, sysdatetime())
					FROM @PHONE_MASTER i
					LEFT OUTER JOIN [dbo].CountryDefinition cd ON i.COUNTRY = cd.ISO2LetterCode;
			END
		ELSE
			BEGIN
			-- PhoneMaster row is not used by any other NamePhoneMaster rows.  Update it.
			UPDATE PhoneMaster
			   SET PhoneMaster.Phone = PM.PHONE,
			       PhoneMaster.Extension = PM.EXTENSION,
				   PhoneMaster.ChangeUser = ISNULL(PM.USER_NAME, suser_sname()), 
				   PhoneMaster.ChangeJob = ISNULL(PM.JOB_NAME, 'J1_SetPhone'), 
				   PhoneMaster.ChangeTime = ISNULL(PM.JOB_TIME, sysdatetime())
			  FROM [dbo].PhoneMaster
			  JOIN @PHONE_MASTER PM ON PhoneMaster.AppID = PM.OldPhoneMasterAppID;
			END
		END
	ELSE
		BEGIN
		-- Update non-key columns
			UPDATE PhoneMaster
			   SET PhoneMaster.PhoneMaskDefAppID = PM.PhoneMaskDefAppID,
			       PhoneMaster.CountryDefinitionAppID = PM.CountryDefinitionAppID,
				   PhoneMaster.ChangeUser = ISNULL(PM.USER_NAME, suser_sname()), 
				   PhoneMaster.ChangeJob = ISNULL(PM.JOB_NAME, 'J1_SetPhone'), 
				   PhoneMaster.ChangeTime = ISNULL(PM.JOB_TIME, sysdatetime())
			  FROM [dbo].PhoneMaster
			  JOIN @PHONE_MASTER PM ON ISNULL(PhoneMaster.PHONE, '0') = ISNULL(PM.PHONE, '0') 
						AND ISNULL(PhoneMaster.EXTENSION, -1) = ISNULL(PM.EXTENSION, -1);
		END

	-- Add PhoneTypeDef rows for address codes that have DATA\FAX Phones and the PhoneTypeDef row doesn't already exist
	INSERT INTO PhoneTypeDef (PhoneType, Description, DisplayOrder, PriorityOrder, ChangeUser, ChangeJob, ChangeTime)
		SELECT TABLE_VALUE, TABLE_DESC, ptd1.maxDisplayOrder + Row_Number() over (order by TABLE_VALUE), ptd2.maxPriorityOrder + Row_Number() over (order by TABLE_VALUE),
						suser_sname(), 'J1_SetPhone', sysdatetime()
		  FROM (
			SELECT rtrim(jam.ADDR_CDE) + ' Data' [TABLE_VALUE], rtrim(jam.ADDR_CDE) + ' Data Phone' [TABLE_DESC]
			  FROM @PHONE_MASTER jam
			 WHERE NOT EXISTS (SELECT 1 FROM [dbo].PhoneTypeDef where PhoneType = rtrim(jam.ADDR_CDE) + ' Data')
			   AND jam.ADDR_CDE <> '*LHP'
			   AND jam.DATA_PHONE IS NOT NULL
			   AND jam.DATA_PHONE <> 0
			UNION
			SELECT rtrim(jam.ADDR_CDE) + ' Fax' [TABLE_VALUE], rtrim(jam.ADDR_CDE) + ' Fax Phone' [TABLE_DESC]
			  FROM @PHONE_MASTER jam
			 WHERE NOT EXISTS (SELECT 1 FROM [dbo].PhoneTypeDef where PhoneType = rtrim(jam.ADDR_CDE) + ' Fax')
			   AND jam.ADDR_CDE <> '*LHP'
			   AND jam.FAX_PHONE IS NOT NULL
			   AND jam.FAX_PHONE <> 0) tbl
			CROSS JOIN (SELECT max(DisplayOrder) [maxDisplayOrder] FROM [dbo].PhoneTypeDef) ptd1
			CROSS JOIN (SELECT max(PriorityOrder) [maxPriorityOrder] FROM [dbo].PhoneTypeDef) ptd2;


	-- A matching PhoneMaster row has been found for the updated Phone
	-- Insert a new NamePhoneMaster row if there isn't one, or update NamePhoneMaster row wth the correct AppID
	IF EXISTS (SELECT 1 FROM [dbo].NamePhoneMaster npm
				JOIN @PHONE_MASTER parm ON npm.AppID = parm.NamePhoneMasterAppID
			   WHERE parm.NamePhoneMasterAppID IS NOT NULL)
		BEGIN
		UPDATE NamePhoneMaster
			SET NamePhoneMaster.PhoneMasterAppID = (SELECT pm.AppID FROM [dbo].PhoneMaster pm
													JOIN @PHONE_MASTER parm ON pm.PHONE = ISNULL(parm.PHONE, '0') 
													AND ISNULL(pm.EXTENSION, -1) = ISNULL(parm.EXTENSION, -1)),
				NamePhoneMaster.NameAddressMasterAppID = parm.NameAddressMasterAppID,
				NamePhoneMaster.SMSCapable = parm.SMSCapable, 
				NamePhoneMaster.PhoneCarrierDefAppID = parm.PhoneCarrierDefAppID,
				NamePhoneMaster.PhoneContactName = parm.PhoneContactName,
				NamePhoneMaster.PhoneVerificationStatusDefAppID = parm.PhoneVerificationStatusDefAppID,
				NamePhoneMaster.PHONE_STS = parm.PHONE_STS,
				NamePhoneMaster.DTE_CONFIRMED = parm.DTE_CONFIRMED, 
				NamePhoneMaster.START_DTE = parm.START_DTE, 
				NamePhoneMaster.END_DTE = parm.END_DTE,
				NamePhoneMaster.PHONE_PRIVATE = parm.PHONE_PRIVATE,
				NamePhoneMaster.ChangeUser = ISNULL(parm.USER_NAME, suser_sname()), 
				NamePhoneMaster.ChangeJob = ISNULL(parm.JOB_NAME, 'J1_SetPhone'), 
				NamePhoneMaster.ChangeTime = ISNULL(parm.JOB_TIME, sysdatetime())
			FROM [dbo].NamePhoneMaster
			JOIN [dbo].PhoneTypeDef ptd ON NamePhoneMaster.PhoneTypeDefAppID = ptd.AppID
			JOIN @PHONE_MASTER parm ON NamePhoneMaster.AppID = parm.NamePhoneMasterAppID
				AND parm.PhoneTypeDefAppID = ptd.AppID
		   WHERE parm.NamePhoneMasterAppID IS NOT NULL;
		END
	ELSE 
		BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].NamePhoneMaster
					JOIN [dbo].PhoneMaster pm ON NamePhoneMaster.PhoneMasterAppID = pm.AppID
					JOIN [dbo].NameMaster nm ON NamePhoneMaster.NameMasterAppID = nm.APPID
					JOIN [dbo].PhoneTypeDef ptd ON NamePhoneMaster.PhoneTypeDefAppID = ptd.AppID
					JOIN @PHONE_MASTER parm ON parm.ID_NUM = nm.ID_NUM AND parm.PhoneTypeDefAppID = ptd.AppID
					)
			BEGIN
			UPDATE NamePhoneMaster
				SET NamePhoneMaster.PhoneMasterAppID = (SELECT pm.AppID FROM [dbo].PhoneMaster pm
														JOIN @PHONE_MASTER parm ON pm.PHONE = ISNULL(parm.PHONE, '0') 
														AND ISNULL(pm.EXTENSION, -1) = ISNULL(parm.EXTENSION, -1)),
					NamePhoneMaster.NameAddressMasterAppID = parm.NameAddressMasterAppID,
					NamePhoneMaster.SMSCapable = parm.SMSCapable, 
					NamePhoneMaster.PhoneCarrierDefAppID = parm.PhoneCarrierDefAppID,
					NamePhoneMaster.PhoneContactName = parm.PhoneContactName,
					NamePhoneMaster.PhoneVerificationStatusDefAppID = parm.PhoneVerificationStatusDefAppID,
					NamePhoneMaster.PHONE_STS = parm.PHONE_STS,
					NamePhoneMaster.DTE_CONFIRMED = parm.DTE_CONFIRMED, 
					NamePhoneMaster.START_DTE = parm.START_DTE, 
					NamePhoneMaster.END_DTE = parm.END_DTE,
					NamePhoneMaster.PHONE_PRIVATE = parm.PHONE_PRIVATE,
					NamePhoneMaster.ChangeUser = ISNULL(parm.USER_NAME, suser_sname()), 
					NamePhoneMaster.ChangeJob = ISNULL(parm.JOB_NAME, 'J1_SetPhone'), 
					NamePhoneMaster.ChangeTime = ISNULL(parm.JOB_TIME, sysdatetime())
				FROM [dbo].NamePhoneMaster
				JOIN [dbo].PhoneMaster pm ON NamePhoneMaster.PhoneMasterAppID = pm.AppID
				JOIN [dbo].NameMaster nm ON NamePhoneMaster.NameMasterAppID = nm.APPID
				JOIN [dbo].PhoneTypeDef ptd ON NamePhoneMaster.PhoneTypeDefAppID = ptd.AppID
				JOIN @PHONE_MASTER parm ON parm.ID_NUM = nm.ID_NUM AND parm.PhoneTypeDefAppID = ptd.AppID;
			END
		ELSE
			BEGIN
			INSERT INTO NamePhoneMaster (NameMasterAppID, PhoneMasterAppID, PhoneTypeDefAppID, NameAddressMasterAppID, 
								PHONE_PRIVATE, PHONE_STS, DTE_CONFIRMED, START_DTE, END_DTE, 
								SMSCapable, PhoneCarrierDefAppID, PhoneContactName, PhoneVerificationStatusDefAppID,
								ChangeUser, ChangeJob, ChangeTime)
			SELECT nm.AppID, pm.AppID, ptd.AppID, parm.NameAddressMasterAppID, -- COALESCE(parm.NameAddressMasterAppID, nam.AppID),
					parm.PHONE_PRIVATE, parm.PHONE_STS, parm.DTE_CONFIRMED, parm.START_DTE, parm.END_DTE,
					parm.SMSCapable, parm.PhoneCarrierDefAppID, parm.PhoneContactName, parm.PhoneVerificationStatusDefAppID,
					suser_sname(), 'J1_SetPhone', sysdatetime()
				FROM (SELECT ID_NUM [ID_NUM], PhoneType, PHONE_PRIVATE [PHONE_PRIVATE], PHONE_STS [PHONE_STS], 
					DTE_CONFIRMED [DTE_CONFIRMED], START_DTE [START_DTE], END_DTE [END_DTE],
					PHONE [PHONE], EXTENSION [EXTENSION], NameAddressMasterAppID [NameAddressMasterAppID], 
					SMSCapable [SMSCapable], PhoneCarrierDefAppID [PhoneCarrierDefAppID], PhoneContactName [PhoneContactName], PhoneVerificationStatusDefAppID [PhoneVerificationStatusDefAppID]
					FROM @PHONE_MASTER) parm
				JOIN [dbo].PhoneMaster pm ON ISNULL(convert(varchar(30), NULLIF(parm.PHONE, '0')), '0') = ISNULL(pm.PHONE , '0') AND
										ISNULL(parm.EXTENSION, -1) = ISNULL(pm.EXTENSION, -1)
				JOIN [dbo].NameMaster nm ON parm.ID_NUM = nm.ID_NUM
				JOIN [dbo].PhoneTypeDef ptd ON parm.PhoneType = ptd.PhoneType
				LEFT OUTER JOIN [dbo].NameAddressMaster nam ON parm.ID_NUM = nam.ID_NUM AND parm.PhoneType = nam.ADDR_CDE
				LEFT OUTER JOIN [dbo].NamePhoneMaster npm ON nm.AppID = npm.NameMasterAppID AND pm.AppID = npm.PhoneMasterAppID AND ptd.AppID = npm.PhoneTypeDefAppID
				WHERE (ISNULL(parm.PHONE, '0') != '0' OR ISNULL(parm.EXTENSION, -1) != -1)
				AND npm.AppID IS NULL
			END
		END
	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE OldPhoneMasterAppID IS NOT NULL)
	BEGIN
	-- See if the old PhoneMaster row is still used.  If not, delete the old row.
	IF (SELECT COUNT(*) FROM [dbo].NamePhoneMaster npm
		JOIN @PHONE_MASTER PM ON npm.PhoneMasterAppID = PM.OldPhoneMasterAppID) = 0 AND
	   (SELECT COUNT(*) FROM [dbo].InteractionPhoneNumberDefinition ipnd
		JOIN @PHONE_MASTER PM ON ipnd.PhoneMasterAppID = PM.OldPhoneMasterAppID) = 0
		BEGIN
		DELETE FROM [dbo].PhoneMaster
		  FROM [dbo].PhoneMaster
		  JOIN @PHONE_MASTER PM ON PhoneMaster.AppID = PM.OldPhoneMasterAppID;
		END
	END

-- DataPhone 
IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE DATA_PHONE IS NOT NULL)
	BEGIN
	SET @PROCEDURE_PART = 'Process Data Phone';
	DECLARE @DataPhoneType varchar(10) = @PhoneType + ' Data';
	IF @PhoneType = '*LHP'
		BEGIN
		SET @DataPhoneType = 'Data';
		END

	exec [dbo].J1_SetPhone @ID_NUM=@ID_NUM,
	@PhoneType=@DataPhoneType,
	@PHONE=@DATA_PHONE,
	@PHONE_STS=@DATA_PHONE_STS, 
	@DTE_CONFIRMED=@DTE_CONFIRMED, 
	@START_DTE=@START_DTE, 
	@END_DTE=@END_DTE, 
	@CountryDefinitionAppID=@CountryDefinitionAppID, 
	@USER_NAME=@USER_NAME, 
	@JOB_NAME=@JOB_NAME, 
	@JOB_TIME=@JOB_TIME, 
	@NameAddressMasterAppID=@NameAddressMasterAppID,
	@PhoneMaskDefAppID=@PhoneMaskDefAppID;

	END

-- FaxPhone 
IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE FAX_PHONE IS NOT NULL)
	BEGIN
	SET @PROCEDURE_PART = 'Process FAX Phone';
	DECLARE @FaxPhoneType varchar(10) = @PhoneType + ' Fax';
	IF @PhoneType = '*LHP'
		BEGIN
		SET @FaxPhoneType = 'Fax';
		END

	exec [dbo].J1_SetPhone @ID_NUM=@ID_NUM,
	@PhoneType=@FaxPhoneType,
	@PHONE=@FAX_PHONE,
	@PHONE_STS=@FAX_PHONE_STS, 
	@DTE_CONFIRMED=@DTE_CONFIRMED, 
	@START_DTE=@START_DTE, 
	@END_DTE=@END_DTE, 
	@CountryDefinitionAppID=@CountryDefinitionAppID, 
	@USER_NAME=@USER_NAME, 
	@JOB_NAME=@JOB_NAME, 
	@JOB_TIME=@JOB_TIME, 
	@NameAddressMasterAppID=@NameAddressMasterAppID,
	@PhoneMaskDefAppID=@PhoneMaskDefAppID;

	END

IF EXISTS (SELECT 1 FROM @PHONE_MASTER WHERE MOBILE_PHONE IS NOT NULL)
	BEGIN
	DECLARE @id int;
	SELECT @id = ID_NUM FROM @PHONE_MASTER;
	EXEC J1_UpdateMobilePhoneForID @id, @MOBILE_PHONE, @MOBILE_PHONE_PRIVA, @MOBILE_PHONE_STS;
	END

SET NOCOUNT OFF;
RETURN 1;
END TRY

BEGIN CATCH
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

