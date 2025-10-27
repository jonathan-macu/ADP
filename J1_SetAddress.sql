USE [TMSEPRD]
GO

/****** Object:  StoredProcedure [dbo].[J1_SetAddress]    Script Date: 9/29/2025 10:02:43 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


--- J1_SetAddress (Patch 3)
CREATE PROCEDURE [dbo].[J1_SetAddress] (
    @NameAddressMasterAppID int NULL = NULL, @ID_NUM int NULL = NULL, @ADDR_CDE varchar(4) NULL = NULL,
    @ADDR_LINE_1 varchar(60) NULL = NULL, @ADDR_LINE_2 varchar(60) NULL = NULL, @ADDR_LINE_3 varchar(60) NULL = NULL, @ATTENTION_LINE char(45) NULL = NULL,
    @CITY varchar(60) NULL = NULL, @STATE char(2) NULL = NULL, @ZIP varchar(20) NULL = NULL, @ZIP5 char(5) NULL = NULL, @ZIP4 char(4) NULL = NULL,
    @COUNTRY char(3) NULL = NULL, @CountryDefinitionAppID int NULL = NULL, @COUNTY char(5) NULL = NULL, @LOCALITY char(4) NULL = NULL,
    @ADDR_STS char(1) NULL = NULL, @CASS_STS varchar(1) NULL = NULL, @DTE_CONFIRMED datetime NULL = NULL, @UPDATE_SOURCE char(1) NULL = NULL,
    @ADDR_TYPE char(1) NULL = NULL, @START_DTE datetime NULL = NULL, @END_DTE datetime NULL = NULL, @YR_START_MON_DAY int NULL = NULL, @YR_END_MON_DAY int NULL = NULL,
    @STOP_ADDR_MAIL varchar(1) NULL = NULL, @ADDR_PRIVATE varchar(1) NULL = NULL, @FIPS_5_1_POST_CDE char(2) NULL = NULL, @POSTNET_BARCDE_ZIP int NULL = NULL,
    @USPS_VALIDATE_DTE datetime NULL = NULL, @LastKnownAddress bit NULL = NULL, 
    @UDEF_1A_1 char(1) NULL = NULL, @UDEF_1A_2 char(1) NULL = NULL, @UDEF_1A_3 char(1) NULL = NULL, @UDEF_2A_1 char(2) NULL = NULL, @UDEF_2A_2 char(2) NULL = NULL,
    @UDEF_3A_1 char(3) NULL = NULL, @UDEF_3A_2 char(3) NULL = NULL, @UDEF_5A_1 char(5) NULL = NULL, @UDEF_10A_1 char(10) NULL = NULL,
    @UDEF_11_2N_1 numeric(11,2) NULL = NULL, @UDEF_ID_1 int NULL = NULL, @UDEF_DTE datetime NULL = NULL,
    @USER_NAME varchar(513) NULL = NULL, @JOB_NAME varchar(63) NULL = NULL, @JOB_TIME datetime NULL = NULL)
AS
 /*-----------------------------------------------------------------------------------------------------------------------------------------------------------
--     File: DS_65164_J1_SetAddress.sql
--     Desc:  Looks at the parameters provided, and decides if the AddressMaster row needs to be created or not.
--				 Associates the address with the NameMaster person. 
--
--     Called by: 
--
--     Author: MHPenrod
--     Initial Version: 
--     Initial User Story: 
--     Date: 07/08/2020
---------------------------------------------------------------------------------------------------------------------------------------------------------------
--     Change History
--  Date:		Author:		Release/WI			Description:
----------------------------------------------------------------------------------------------------------------------------------------------------------------
-- 08/26/2021	MHPenrod						Remove NameAddressMaster.CASS_STS references
-- 02/02/2022	MHPenrod						Corrected JOIN on line 298
-- 08/06/2024	TRPrice		2024.1/65164		Add stored procedure to normalize address data in AddressMaster to eliminate duplicates
-- 07/01/2025	TRPrice		2024.2.0.3/110324	Only process udef fields when at least one is not null.
------------------------------------------------------------------------------------------------------------------------------------------------------------------*/


BEGIN

DECLARE @PROCEDURE_PART VARCHAR(255), @INITIAL_TRAN_COUNT INT, @AddressMasterAppID INT, @id int, @addr char(4);
SELECT @INITIAL_TRAN_COUNT = @@TRANCOUNT;
SET NOCOUNT ON;

BEGIN TRY
SET @PROCEDURE_PART = 'Initial Validations';

SET @PROCEDURE_PART = 'Initialization';
DECLARE @ADDRESS_MASTER TABLE (
    NameAddressMasterAppID INT NULL,
    ID_NUM INT NULL,
    ADDR_CDE CHAR(4) NULL,
    ADDR_STS CHAR(1) NULL,
    CASS_STS CHAR(1) NULL,
    DTE_CONFIRMED DATETIME NULL,
    UPDATE_SOURCE CHAR(1) NULL,
    ADDR_TYPE CHAR(1) NULL,
    START_DTE DATETIME NULL,
    END_DTE DATETIME NULL,
    YR_START_MON_DAY INT NULL,
    YR_END_MON_DAY INT NULL,
    STOP_ADDR_MAIL CHAR(1) NULL,
    ADDR_PRIVATE CHAR(1) NULL,
    ATTENTION_LINE CHAR(45) NULL,
    ADDR_LINE_1 VARCHAR(60) NULL,
    ADDR_LINE_2 VARCHAR(60) NULL,
    ADDR_LINE_3 VARCHAR(60) NULL,
    CITY CHAR(60) NULL,
    STATE CHAR(2) NULL,
    ZIP CHAR(20) NULL,
    ZIP5 CHAR(5) NULL,
    ZIP4 CHAR(4) NULL,
    COUNTRY CHAR(3) NULL,
    CountryDefinitionAppID INT NULL,
    COUNTY CHAR(5) NULL,
    LOCALITY CHAR(4) NULL,
    FIPS_5_1_POST_CDE CHAR(2) NULL,
    POSTNET_BARCDE_ZIP INT NULL,
    USPS_VALIDATE_DTE DATETIME NULL,
    LastKnownAddress bit NULL,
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
    OldAddressMasterAppID INT NULL
    )

INSERT INTO @ADDRESS_MASTER (NameAddressMasterAppID, ID_NUM, ADDR_CDE, ADDR_STS, CASS_STS, DTE_CONFIRMED, UPDATE_SOURCE, ADDR_TYPE, START_DTE, END_DTE,
    YR_START_MON_DAY, YR_END_MON_DAY, STOP_ADDR_MAIL, ADDR_PRIVATE, ATTENTION_LINE, ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, 
    CITY, STATE, ZIP, ZIP5, ZIP4, COUNTRY, CountryDefinitionAppID, COUNTY, LOCALITY, FIPS_5_1_POST_CDE, POSTNET_BARCDE_ZIP, 
    USPS_VALIDATE_DTE, LastKnownAddress,
    UDEF_1A_1, UDEF_1A_2, UDEF_1A_3, UDEF_2A_1, UDEF_2A_2, UDEF_3A_1, UDEF_3A_2, UDEF_5A_1, UDEF_10A_1, UDEF_11_2N_1, UDEF_ID_1, UDEF_DTE,
    USER_NAME, JOB_NAME, JOB_TIME)
    VALUES (@NameAddressMasterAppID, @ID_NUM, @ADDR_CDE, @ADDR_STS, ISNULL(@CASS_STS, 'U'), @DTE_CONFIRMED, @UPDATE_SOURCE, @ADDR_TYPE, @START_DTE, @END_DTE, 
            @YR_START_MON_DAY, @YR_END_MON_DAY, ISNULL(@STOP_ADDR_MAIL, 'N'), ISNULL(@ADDR_PRIVATE, 'N'), @ATTENTION_LINE, @ADDR_LINE_1, @ADDR_LINE_2, @ADDR_LINE_3, 
            @CITY, @STATE, @ZIP, @ZIP5, @ZIP4, @COUNTRY, @CountryDefinitionAppID, @COUNTY, @LOCALITY, @FIPS_5_1_POST_CDE, @POSTNET_BARCDE_ZIP, 
            @USPS_VALIDATE_DTE, @LastKnownAddress, 
            @UDEF_1A_1, @UDEF_1A_2, @UDEF_1A_3, @UDEF_2A_1, @UDEF_2A_2, @UDEF_3A_1, @UDEF_3A_2, @UDEF_5A_1, @UDEF_10A_1, @UDEF_11_2N_1, @UDEF_ID_1, @UDEF_DTE,
            @USER_NAME, @JOB_NAME, @JOB_TIME);

IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER WHERE NameAddressMasterAppID IS NOT NULL AND (ID_NUM IS NULL OR ADDR_CDE IS NULL))
    BEGIN
    UPDATE AM
       SET AM.ID_NUM = nam.ID_NUM,
           AM.ADDR_CDE = nam.ADDR_CDE
      FROM @ADDRESS_MASTER AM
          JOIN DBO.NameAddressMaster nam 
            ON AM.NameAddressMasterAppID = nam.AppID;
    END

IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER WHERE NameAddressMasterAppID IS NULL AND (ID_NUM IS NOT NULL AND ADDR_CDE IS NOT NULL))
    AND EXISTS (SELECT 1 FROM NameAddressMaster nam
                JOIN @ADDRESS_MASTER am ON nam.ID_NUM = am.ID_NUM AND nam.ADDR_CDE = am.ADDR_CDE)
    BEGIN
    UPDATE AM
       SET AM.NameAddressMasterAppID = nam.AppID
      FROM @ADDRESS_MASTER AM
      JOIN DBO.NameAddressMaster nam ON AM.ID_NUM = nam.ID_NUM AND AM.ADDR_CDE = nam.ADDR_CDE;
    END

IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER WHERE NameAddressMasterAppID IS NOT NULL)
    BEGIN
    UPDATE AM
       SET AM.OldAddressMasterAppID = nam.AddressMasterAppID
      FROM @ADDRESS_MASTER AM
      JOIN DBO.NameAddressMaster nam ON nam.AppID = AM.NameAddressMasterAppID;
    END

BEGIN TRAN;
-- If the input address fields match at least one row, normalize the data to eliminate any duplicates.
SELECT TOP 1 @AddressMasterAppID = am.AppID
FROM AddressMaster am 
JOIN @ADDRESS_MASTER am1
ON ISNULL(am.ADDR_LINE_1,'') = ISNULL(am1.ADDR_LINE_1,'')
AND ISNULL(am.ADDR_LINE_2,'') = ISNULL(am1.ADDR_LINE_2,'')
AND ISNULL(am.ADDR_LINE_3,'') = ISNULL(am1.ADDR_LINE_3,'')
AND ISNULL(am.CITY,'') = ISNULL(am1.CITY,'')
AND ISNULL(am.STATE,'') = ISNULL(am1.STATE,'')
AND ISNULL(am.PostalCode,'') = ISNULL(am1.ZIP,'')
AND ISNULL(am.COUNTRY,'') = ISNULL(am1.COUNTRY,'')
AND ISNULL(am.COUNTY,'') = ISNULL(am1.COUNTY,'')
AND ISNULL(am.LOCALITY,'') = ISNULL(am1.LOCALITY,'');
IF @AddressMasterAppID IS NOT NULL
BEGIN
    EXEC J1_NormalizeAddress @AddressMasterAppID;
END

-- If updating the actual address columns, check if the new address data already exists in AddressMaster.
--		If so, then update NameAddressMaster to use the correct AddressMaster AppID
--		If not, Check if the AddressMaster row is used by any other NameAddressMaster row(s).
--			If so, then create a new AddressMaster row, and update the NameAddressMaster AppID to match the new row.
--			If not, then simply update the existing AddressMaster row data.
IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER i
        JOIN (SELECT nam.ID_NUM, nam.ADDR_CDE, am.ADDR_LINE_1, am.ADDR_LINE_2, am.ADDR_LINE_3, am.CITY, am.STATE, am.PostalCode [ZIP], am.COUNTRY, am.COUNTY, am.LOCALITY
                FROM DBO.NameAddressMaster nam
                JOIN DBO.AddressMaster am ON nam.AddressMasterAppID = am.AppID) d ON i.ID_NUM = d.ID_NUM AND i.ADDR_CDE = d.ADDR_CDE
        WHERE ISNULL(i.ADDR_LINE_1, '') <> ISNULL(d.ADDR_LINE_1, '') 
           OR ISNULL(i.ADDR_LINE_2, '') <> ISNULL(d.ADDR_LINE_2, '') 
           OR ISNULL(i.ADDR_LINE_3, '') <> ISNULL(d.ADDR_LINE_3, '') 
           OR ISNULL(i.CITY, '') <> ISNULL(d.CITY, '') 
           OR ISNULL(i.STATE, '') <> ISNULL(d.STATE, '') 
           OR ISNULL(i.ZIP, '') <> ISNULL(d.ZIP, '') 
           OR ISNULL(i.COUNTRY, '') <> ISNULL(d.COUNTRY, '') 
           OR ISNULL(i.COUNTY, '') <> ISNULL(d.COUNTY, '') 
           OR ISNULL(i.LOCALITY, '') <> ISNULL(d.LOCALITY, ''))
    BEGIN
    SET @PROCEDURE_PART = 'AddressMaster Key Columns Changed';
    -- Check to see if the new address column values already exist as an AddressMaster row
    IF EXISTS (SELECT 1 FROM DBO.AddressMaster a CROSS JOIN @ADDRESS_MASTER AM
            WHERE ISNULL(a.ADDR_LINE_1, '') = ISNULL(AM.ADDR_LINE_1, '') 
                AND ISNULL(a.ADDR_LINE_2, '') = ISNULL(AM.ADDR_LINE_2, '') 
                AND ISNULL(a.ADDR_LINE_3, '') = ISNULL(AM.ADDR_LINE_3, '') 
                AND ISNULL(a.CITY, '') = ISNULL(AM.CITY, '') 
                AND ISNULL(a.STATE, '') = ISNULL(AM.STATE, '') 
                AND ISNULL(a.PostalCode, '') = ISNULL(AM.ZIP, '') 
                AND ISNULL(a.COUNTRY, '') = ISNULL(AM.COUNTRY, '') 
                AND ISNULL(a.COUNTY, '') = ISNULL(AM.COUNTY, '') 
                AND ISNULL(a.LOCALITY, '') = ISNULL(AM.LOCALITY, ''))
        BEGIN
        IF NOT EXISTS (SELECT 1 FROM NameAddressMaster d JOIN @ADDRESS_MASTER i ON i.ID_NUM = d.ID_NUM AND i.ADDR_CDE = d.ADDR_CDE)
            BEGIN
            SET @PROCEDURE_PART = 'Create NameAddressMaster row 1';
            -- NameAddressMAster row does not exist - create it
            WITH NewAddrMstr (AppID, ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, CITY, STATE, PostalCode, COUNTRY, COUNTY, LOCALITY) AS
                (
                SELECT am.AppID, am.ADDR_LINE_1, am.ADDR_LINE_2, am.ADDR_LINE_3, am.CITY, am.STATE, am.PostalCode, am.COUNTRY, am.COUNTY, am.LOCALITY
                  FROM DBO.AddressMaster am
                  JOIN @ADDRESS_MASTER i ON ISNULL(am.ADDR_LINE_1, '') = ISNULL(i.ADDR_LINE_1, '') 
                   AND ISNULL(am.ADDR_LINE_2, '') = ISNULL(i.ADDR_LINE_2, '') 
                   AND ISNULL(am.ADDR_LINE_3, '') = ISNULL(i.ADDR_LINE_3, '') 
                   AND ISNULL(am.CITY, '') = ISNULL(i.CITY, '') 
                   AND ISNULL(am.STATE, '') = ISNULL(i.STATE, '') 
                   AND ISNULL(am.PostalCode, '') = ISNULL(i.ZIP, '') 
                   AND ISNULL(am.COUNTRY, '') = ISNULL(i.COUNTRY, '') 
                   AND ISNULL(am.COUNTY, '') = ISNULL(i.COUNTY, '') 
                   AND ISNULL(am.LOCALITY, '') = ISNULL(i.LOCALITY, '')
                )
            INSERT INTO DBO.NameAddressMaster (NameMasterAppID, AddressMasterAppID, AddressCodeDefAppID, ID_NUM, ADDR_CDE, 
                                        ADDR_STS, DTE_CONFIRMED, UPDATE_SOURCE, ADDR_TYPE, START_DTE, END_DTE, 
                                        YR_START_MON_DAY, YR_END_MON_DAY, STOP_ADDR_MAIL, ADDR_PRIVATE, ATTENTION_LINE, 
                                        ChangeUser, ChangeJob, ChangeTime)
                SELECT DISTINCT nm.AppID, nam.AppID, acd.AppID, i.ID_NUM, i.ADDR_CDE, 
                        i.ADDR_STS, i.DTE_CONFIRMED, i.UPDATE_SOURCE, i.ADDR_TYPE, i.START_DTE, i.END_DTE, 
                        i.YR_START_MON_DAY, i.YR_END_MON_DAY, ISNULL(i.STOP_ADDR_MAIL, 'N'), ISNULL(i.ADDR_PRIVATE, 'N'), i.ATTENTION_LINE, 
                        ISNULL(i.USER_NAME, suser_sname()), ISNULL(i.JOB_NAME, 'J1_SetAddress'), ISNULL(i.JOB_TIME, sysdatetime())
                  FROM @ADDRESS_MASTER i
                  JOIN NewAddrMstr nam ON ISNULL(i.ADDR_LINE_1, '') = ISNULL(nam.ADDR_LINE_1, '')
                                AND ISNULL(i.ADDR_LINE_2, '') = ISNULL(nam.ADDR_LINE_2, '')
                                AND ISNULL(i.ADDR_LINE_3, '') = ISNULL(nam.ADDR_LINE_3, '')
                                AND ISNULL(i.CITY, '') = ISNULL(nam.CITY, '')
                                AND ISNULL(i.STATE, '') = ISNULL(nam.STATE, '')
                                AND ISNULL(i.ZIP, '') = ISNULL(nam.PostalCode, '')
                                AND ISNULL(i.COUNTRY, '') = ISNULL(nam.COUNTRY, '')
                                AND ISNULL(i.COUNTY, '') = ISNULL(nam.COUNTY, '')
                                AND ISNULL(i.LOCALITY, '') = ISNULL(nam.LOCALITY, '')
                  JOIN DBO.NameMaster nm ON nm.ID_NUM = i.ID_NUM
                  JOIN DBO.AddressCodeDef acd ON i.ADDR_CDE = acd.AddressCode
                  LEFT OUTER JOIN DBO.NameAddressMaster na ON na.ID_NUM = i.ID_NUM AND na.ADDR_CDE = i.ADDR_CDE
                 WHERE na.APPID IS NULL;
            END
        ELSE
            BEGIN
            SET @PROCEDURE_PART = 'Update NameAddressMaster row 1';
            -- A matching AddressMaster row has been found for the updated Address, update NameAddressMaster row wth the correct AppID
            UPDATE DBO.NameAddressMaster
                SET NameAddressMaster.AddressMasterAppID = a.AppID
                FROM DBO.NameAddressMaster
                CROSS JOIN @ADDRESS_MASTER AM
                JOIN DBO.AddressMaster a ON ISNULL(a.ADDR_LINE_1, '') = ISNULL(AM.ADDR_LINE_1, '') 
                    AND ISNULL(a.ADDR_LINE_2, '') = ISNULL(AM.ADDR_LINE_2, '') 
                    AND ISNULL(a.ADDR_LINE_3, '') = ISNULL(AM.ADDR_LINE_3, '') 
                    AND ISNULL(a.CITY, '') = ISNULL(AM.CITY, '') 
                    AND ISNULL(a.STATE, '') = ISNULL(AM.STATE, '') 
                    AND ISNULL(a.PostalCode, '') = ISNULL(AM.ZIP, '') 
                    AND ISNULL(a.COUNTRY, '') = ISNULL(AM.COUNTRY, '') 
                    AND ISNULL(a.COUNTY, '') = ISNULL(AM.COUNTY, '') 
                    AND ISNULL(a.LOCALITY, '') = ISNULL(AM.LOCALITY, '')
                WHERE NameAddressMaster.ID_NUM = AM.ID_NUM
                  AND NameAddressMaster.ADDR_CDE = AM.ADDR_CDE;
            END
        END
    ELSE
        BEGIN
        SET @PROCEDURE_PART = 'AddressMaster New Key Columns not found';
        -- The new address column values do NOT exist in an AddressMaster row
        -- Check to see if the current AddressMaster row is used by more than the current NameAddressMaster row
        SELECT @AddressMasterAppID = AddressMasterAppID,
                @id = AM.ID_NUM, 
                @addr = AM.ADDR_CDE
          FROM DBO.NameAddressMaster 
          JOIN @ADDRESS_MASTER AM ON NameAddressMaster.ID_NUM = AM.ID_NUM AND NameAddressMaster.ADDR_CDE = AM.ADDR_CDE;
        IF (SELECT COUNT(*) FROM DBO.NameAddressMaster 
            WHERE AddressMasterAppID = @AddressMasterAppID
                AND (ID_NUM <> @id OR ADDR_CDE <> @addr)) > 0
            BEGIN
            SET @PROCEDURE_PART = 'Create AddressMaster row 2';
            -- AddressMaster row is used by other NameAddressMaster row(s).  Create new AddressMaster row and use it.
            INSERT INTO DBO.AddressMaster (ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, CITY, STATE, PostalCode, COUNTRY, COUNTY, LOCALITY, 
                                    ZIP5, ZIP4, FIPS_5_1_POST_CDE, POSTNET_BARCDE_ZIP, USPS_VALIDATE_DTE, CASS_STS, CountryDefinitionAppID,
                                    ChangeUser, ChangeJob, ChangeTime)
                SELECT DISTINCT i.ADDR_LINE_1, i.ADDR_LINE_2, i.ADDR_LINE_3, i.CITY, i.STATE, i.ZIP, i.COUNTRY, i.COUNTY, i.LOCALITY, 
                        CASE WHEN LEN(i.ZIP) > 4 AND i.COUNTRY = 'US' THEN LEFT(LTRIM(RTRIM(i.ZIP)),5) ELSE NULL END, 
                        CASE WHEN LEN(i.ZIP) > 8 AND i.COUNTRY = 'US' THEN RIGHT(LTRIM(RTRIM(i.ZIP)),4) ELSE NULL END, 
                        i.FIPS_5_1_POST_CDE, i.POSTNET_BARCDE_ZIP, i.USPS_VALIDATE_DTE, ISNULL(i.CASS_STS, 'U'), cd.AppID,
                        ISNULL(i.USER_NAME, suser_sname()), ISNULL(i.JOB_NAME, 'J1_SetAddress'), ISNULL(i.JOB_TIME, sysdatetime())
                    FROM @ADDRESS_MASTER i
                    LEFT OUTER JOIN DBO.CountryDefinition cd ON i.COUNTRY = cd.ISO2LetterCode;

            IF NOT EXISTS (SELECT 1 FROM NameAddressMaster d JOIN @ADDRESS_MASTER i ON i.ID_NUM = d.ID_NUM AND i.ADDR_CDE = d.ADDR_CDE)
                BEGIN
                SET @PROCEDURE_PART = 'Create NameAddressMaster row';
                -- NameAddressMAster row does not exist - create it
                WITH NewAddrMstr (AppID, ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, CITY, STATE, PostalCode, COUNTRY, COUNTY, LOCALITY) AS
                    (
                    SELECT am.AppID, am.ADDR_LINE_1, am.ADDR_LINE_2, am.ADDR_LINE_3, am.CITY, am.STATE, am.PostalCode, am.COUNTRY, am.COUNTY, am.LOCALITY
                        FROM DBO.AddressMaster am
                        JOIN @ADDRESS_MASTER i ON ISNULL(am.ADDR_LINE_1, '') = ISNULL(i.ADDR_LINE_1, '') 
                        AND ISNULL(am.ADDR_LINE_2, '') = ISNULL(i.ADDR_LINE_2, '') 
                        AND ISNULL(am.ADDR_LINE_3, '') = ISNULL(i.ADDR_LINE_3, '') 
                        AND ISNULL(am.CITY, '') = ISNULL(i.CITY, '') 
                        AND ISNULL(am.STATE, '') = ISNULL(i.STATE, '') 
                        AND ISNULL(am.PostalCode, '') = ISNULL(i.ZIP, '') 
                        AND ISNULL(am.COUNTRY, '') = ISNULL(i.COUNTRY, '') 
                        AND ISNULL(am.COUNTY, '') = ISNULL(i.COUNTY, '') 
                        AND ISNULL(am.LOCALITY, '') = ISNULL(i.LOCALITY, '')
                    )
                INSERT INTO DBO.NameAddressMaster (NameMasterAppID, AddressMasterAppID, AddressCodeDefAppID, ID_NUM, ADDR_CDE, 
                                            ADDR_STS, DTE_CONFIRMED, UPDATE_SOURCE, ADDR_TYPE, START_DTE, END_DTE, 
                                            YR_START_MON_DAY, YR_END_MON_DAY, STOP_ADDR_MAIL, ADDR_PRIVATE, ATTENTION_LINE, 
                                            ChangeUser, ChangeJob, ChangeTime)
                    SELECT DISTINCT nm.AppID, nam.AppID, acd.AppID, i.ID_NUM, i.ADDR_CDE, 
                            i.ADDR_STS, i.DTE_CONFIRMED, i.UPDATE_SOURCE, i.ADDR_TYPE, i.START_DTE, i.END_DTE, 
                            i.YR_START_MON_DAY, i.YR_END_MON_DAY, ISNULL(i.STOP_ADDR_MAIL, 'N'), ISNULL(i.ADDR_PRIVATE, 'N'), i.ATTENTION_LINE, 
                            ISNULL(i.USER_NAME, suser_sname()), ISNULL(i.JOB_NAME, 'J1_SetAddress'), ISNULL(i.JOB_TIME, sysdatetime())
                        FROM @ADDRESS_MASTER i
                        JOIN NewAddrMstr nam ON ISNULL(i.ADDR_LINE_1, '') = ISNULL(nam.ADDR_LINE_1, '')
                                    AND ISNULL(i.ADDR_LINE_2, '') = ISNULL(nam.ADDR_LINE_2, '')
                                    AND ISNULL(i.ADDR_LINE_3, '') = ISNULL(nam.ADDR_LINE_3, '')
                                    AND ISNULL(i.CITY, '') = ISNULL(nam.CITY, '')
                                    AND ISNULL(i.STATE, '') = ISNULL(nam.STATE, '')
                                    AND ISNULL(i.ZIP, '') = ISNULL(nam.PostalCode, '')
                                    AND ISNULL(i.COUNTRY, '') = ISNULL(nam.COUNTRY, '')
                                    AND ISNULL(i.COUNTY, '') = ISNULL(nam.COUNTY, '')
                                    AND ISNULL(i.LOCALITY, '') = ISNULL(nam.LOCALITY, '')
                        JOIN DBO.NameMaster nm ON nm.ID_NUM = i.ID_NUM
                        JOIN DBO.AddressCodeDef acd ON i.ADDR_CDE = acd.AddressCode
                        LEFT OUTER JOIN DBO.NameAddressMaster na ON na.ID_NUM = i.ID_NUM AND na.ADDR_CDE = i.ADDR_CDE
                        WHERE na.APPID IS NULL;
                END
            ELSE
                BEGIN
                SET @PROCEDURE_PART = 'Update NameAddressMaster';
                -- Update NameAddressMaster to reference the new AddressMaster row
                UPDATE DBO.NameAddressMaster
                    SET NameAddressMaster.AddressMasterAppID = a.AppID
                    FROM DBO.NameAddressMaster
                    JOIN @ADDRESS_MASTER AM ON NameAddressMaster.ID_NUM = AM.ID_NUM AND NameAddressMaster.ADDR_CDE = AM.ADDR_CDE
                    JOIN DBO.AddressMaster a ON ISNULL(a.ADDR_LINE_1, '') = ISNULL(AM.ADDR_LINE_1, '') 
                        AND ISNULL(a.ADDR_LINE_2, '') = ISNULL(AM.ADDR_LINE_2, '') 
                        AND ISNULL(a.ADDR_LINE_3, '') = ISNULL(AM.ADDR_LINE_3, '') 
                        AND ISNULL(a.CITY, '') = ISNULL(AM.CITY, '') 
                        AND ISNULL(a.STATE, '') = ISNULL(AM.STATE, '') 
                        AND ISNULL(a.PostalCode, '') = ISNULL(AM.ZIP, '') 
                        AND ISNULL(a.COUNTRY, '') = ISNULL(AM.COUNTRY, '') 
                        AND ISNULL(a.COUNTY, '') = ISNULL(AM.COUNTY, '') 
                        AND ISNULL(a.LOCALITY, '') = ISNULL(AM.LOCALITY, '');
                END
            END
        ELSE
            BEGIN
            -- AddressMaster row is NOT used by other NameAddressMaster row(s).
            IF NOT EXISTS (SELECT 1 FROM NameAddressMaster d JOIN @ADDRESS_MASTER i ON i.ID_NUM = d.ID_NUM AND i.ADDR_CDE = d.ADDR_CDE)
                BEGIN
                SET @PROCEDURE_PART = 'Create NameAddressMaster row 2';
                -- NameAddressMAster row does not exist - create it
                WITH NewAddrMstr (AppID, ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, CITY, STATE, PostalCode, COUNTRY, COUNTY, LOCALITY) AS
                    (
                    SELECT am.AppID, am.ADDR_LINE_1, am.ADDR_LINE_2, am.ADDR_LINE_3, am.CITY, am.STATE, am.PostalCode, am.COUNTRY, am.COUNTY, am.LOCALITY
                        FROM DBO.AddressMaster am
                        JOIN @ADDRESS_MASTER i ON ISNULL(am.ADDR_LINE_1, '') = ISNULL(i.ADDR_LINE_1, '') 
                        AND ISNULL(am.ADDR_LINE_2, '') = ISNULL(i.ADDR_LINE_2, '') 
                        AND ISNULL(am.ADDR_LINE_3, '') = ISNULL(i.ADDR_LINE_3, '') 
                        AND ISNULL(am.CITY, '') = ISNULL(i.CITY, '') 
                        AND ISNULL(am.STATE, '') = ISNULL(i.STATE, '') 
                        AND ISNULL(am.PostalCode, '') = ISNULL(i.ZIP, '') 
                        AND ISNULL(am.COUNTRY, '') = ISNULL(i.COUNTRY, '') 
                        AND ISNULL(am.COUNTY, '') = ISNULL(i.COUNTY, '') 
                        AND ISNULL(am.LOCALITY, '') = ISNULL(i.LOCALITY, '')
                    )
                INSERT INTO DBO.NameAddressMaster (NameMasterAppID, AddressMasterAppID, AddressCodeDefAppID, ID_NUM, ADDR_CDE, 
                                            ADDR_STS, DTE_CONFIRMED, UPDATE_SOURCE, ADDR_TYPE, START_DTE, END_DTE, 
                                            YR_START_MON_DAY, YR_END_MON_DAY, STOP_ADDR_MAIL, ADDR_PRIVATE, ATTENTION_LINE, 
                                            ChangeUser, ChangeJob, ChangeTime)
                    SELECT DISTINCT nm.AppID, nam.AppID, acd.AppID, i.ID_NUM, i.ADDR_CDE, 
                            i.ADDR_STS, i.DTE_CONFIRMED, i.UPDATE_SOURCE, i.ADDR_TYPE, i.START_DTE, i.END_DTE, 
                            i.YR_START_MON_DAY, i.YR_END_MON_DAY, ISNULL(i.STOP_ADDR_MAIL, 'N'), ISNULL(i.ADDR_PRIVATE, 'N'), i.ATTENTION_LINE, 
                            ISNULL(i.USER_NAME, suser_sname()), ISNULL(i.JOB_NAME, 'J1_SetAddress'), ISNULL(i.JOB_TIME, sysdatetime())
                        FROM @ADDRESS_MASTER i
                        JOIN NewAddrMstr nam ON ISNULL(i.ADDR_LINE_1, '') = ISNULL(nam.ADDR_LINE_1, '')
                                    AND ISNULL(i.ADDR_LINE_2, '') = ISNULL(nam.ADDR_LINE_2, '')
                                    AND ISNULL(i.ADDR_LINE_3, '') = ISNULL(nam.ADDR_LINE_3, '')
                                    AND ISNULL(i.CITY, '') = ISNULL(nam.CITY, '')
                                    AND ISNULL(i.STATE, '') = ISNULL(nam.STATE, '')
                                    AND ISNULL(i.ZIP, '') = ISNULL(nam.PostalCode, '')
                                    AND ISNULL(i.COUNTRY, '') = ISNULL(nam.COUNTRY, '')
                                    AND ISNULL(i.COUNTY, '') = ISNULL(nam.COUNTY, '')
                                    AND ISNULL(i.LOCALITY, '') = ISNULL(nam.LOCALITY, '')
                        JOIN DBO.NameMaster nm ON nm.ID_NUM = i.ID_NUM
                        JOIN DBO.AddressCodeDef acd ON i.ADDR_CDE = acd.AddressCode
                        LEFT OUTER JOIN DBO.NameAddressMaster na ON na.ID_NUM = i.ID_NUM AND na.ADDR_CDE = i.ADDR_CDE
                        WHERE na.APPID IS NULL;
                END
            ELSE
                BEGIN
                SET @PROCEDURE_PART = 'Update AddressMaster row 3';
                -- AddressMaster row is NOT used by other NameAddressMaster row(s).  Simply Update AddressMaster row.
                UPDATE DBO.AddressMaster 
                    SET ADDR_LINE_1 = i.ADDR_LINE_1, 
                        ADDR_LINE_2 = i.ADDR_LINE_2, 
                        ADDR_LINE_3 = i.ADDR_LINE_3, 
                        CITY = i.CITY, 
                        STATE = i.STATE, 
                        PostalCode = i.ZIP, 
                        COUNTRY = i.COUNTRY, 
                        COUNTY = i.COUNTY, 
                        LOCALITY = i.LOCALITY, 
                        ZIP5 = CASE WHEN LEN(i.ZIP) > 4 AND i.COUNTRY = 'US' THEN LEFT(LTRIM(RTRIM(i.ZIP)),5) ELSE NULL END, 
                        ZIP4 = CASE WHEN LEN(i.ZIP) > 8 AND i.COUNTRY = 'US' THEN RIGHT(LTRIM(RTRIM(i.ZIP)),4) ELSE NULL END, 
                        FIPS_5_1_POST_CDE = i.FIPS_5_1_POST_CDE, 
                        POSTNET_BARCDE_ZIP = i.POSTNET_BARCDE_ZIP, 
                        USPS_VALIDATE_DTE = i.USPS_VALIDATE_DTE, 
                        CASS_STS = ISNULL(i.CASS_STS, 'U'), 
                        CountryDefinitionAppID = cd.AppID,
                        ChangeUser = ISNULL(i.USER_NAME, suser_sname()), 
                        ChangeJob = ISNULL(i.JOB_NAME, 'J1_SetAddress'), 
                        ChangeTime = ISNULL(i.JOB_TIME, sysdatetime())
                    FROM DBO.AddressMaster
                    JOIN @ADDRESS_MASTER i ON AddressMaster.AppID = @AddressMasterAppID
                    LEFT OUTER JOIN DBO.CountryDefinition cd ON i.COUNTRY = cd.ISO2LetterCode;
                END
            END
        END
    END
ELSE
    BEGIN
    -- Address not found or there were no differences.
    IF NOT EXISTS (SELECT 1 FROM DBO.AddressMaster a CROSS JOIN @ADDRESS_MASTER AM
            WHERE ISNULL(a.ADDR_LINE_1, '') = ISNULL(AM.ADDR_LINE_1, '') 
                AND ISNULL(a.ADDR_LINE_2, '') = ISNULL(AM.ADDR_LINE_2, '') 
                AND ISNULL(a.ADDR_LINE_3, '') = ISNULL(AM.ADDR_LINE_3, '') 
                AND ISNULL(a.CITY, '') = ISNULL(AM.CITY, '') 
                AND ISNULL(a.STATE, '') = ISNULL(AM.STATE, '') 
                AND ISNULL(a.PostalCode, '') = ISNULL(AM.ZIP, '') 
                AND ISNULL(a.COUNTRY, '') = ISNULL(AM.COUNTRY, '') 
                AND ISNULL(a.COUNTY, '') = ISNULL(AM.COUNTY, '') 
                AND ISNULL(a.LOCALITY, '') = ISNULL(AM.LOCALITY, ''))
        BEGIN
        -- Create it.
        INSERT INTO DBO.AddressMaster (ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, CITY, STATE, PostalCode, COUNTRY, COUNTY, LOCALITY, 
                                ZIP5, ZIP4, FIPS_5_1_POST_CDE, POSTNET_BARCDE_ZIP, USPS_VALIDATE_DTE, CASS_STS, CountryDefinitionAppID,
                                ChangeUser, ChangeJob, ChangeTime)
            SELECT DISTINCT i.ADDR_LINE_1, i.ADDR_LINE_2, i.ADDR_LINE_3, i.CITY, i.STATE, i.ZIP, i.COUNTRY, i.COUNTY, i.LOCALITY, 
                    CASE WHEN LEN(i.ZIP) > 4 AND i.COUNTRY = 'US' THEN LEFT(LTRIM(RTRIM(i.ZIP)),5) ELSE NULL END, 
                    CASE WHEN LEN(i.ZIP) > 8 AND i.COUNTRY = 'US' THEN RIGHT(LTRIM(RTRIM(i.ZIP)),4) ELSE NULL END, 
                    i.FIPS_5_1_POST_CDE, i.POSTNET_BARCDE_ZIP, i.USPS_VALIDATE_DTE, ISNULL(i.CASS_STS, 'U'), cd.AppID,
                    ISNULL(i.USER_NAME, suser_sname()), ISNULL(i.JOB_NAME, 'J1_SetAddress'), ISNULL(i.JOB_TIME, sysdatetime())
                FROM @ADDRESS_MASTER i
                LEFT OUTER JOIN DBO.CountryDefinition cd ON i.COUNTRY = cd.ISO2LetterCode;
        END

    IF NOT EXISTS (SELECT 1 FROM DBO.NameAddressMaster d JOIN @ADDRESS_MASTER i ON i.ID_NUM = d.ID_NUM AND i.ADDR_CDE = d.ADDR_CDE)
        BEGIN
        SET @PROCEDURE_PART = 'Create NameAddressMaster row';
        -- NameAddressMAster row does not exist - create it
        WITH NewAddrMstr (AppID, ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, CITY, STATE, PostalCode, COUNTRY, COUNTY, LOCALITY) AS
            (
            SELECT am.AppID, am.ADDR_LINE_1, am.ADDR_LINE_2, am.ADDR_LINE_3, am.CITY, am.STATE, am.PostalCode, am.COUNTRY, am.COUNTY, am.LOCALITY
                FROM DBO.AddressMaster am
                JOIN @ADDRESS_MASTER i ON ISNULL(am.ADDR_LINE_1, '') = ISNULL(i.ADDR_LINE_1, '') 
                AND ISNULL(am.ADDR_LINE_2, '') = ISNULL(i.ADDR_LINE_2, '') 
                AND ISNULL(am.ADDR_LINE_3, '') = ISNULL(i.ADDR_LINE_3, '') 
                AND ISNULL(am.CITY, '') = ISNULL(i.CITY, '') 
                AND ISNULL(am.STATE, '') = ISNULL(i.STATE, '') 
                AND ISNULL(am.PostalCode, '') = ISNULL(i.ZIP, '') 
                AND ISNULL(am.COUNTRY, '') = ISNULL(i.COUNTRY, '') 
                AND ISNULL(am.COUNTY, '') = ISNULL(i.COUNTY, '') 
                AND ISNULL(am.LOCALITY, '') = ISNULL(i.LOCALITY, '')
            )
        INSERT INTO DBO.NameAddressMaster (NameMasterAppID, AddressMasterAppID, AddressCodeDefAppID, ID_NUM, ADDR_CDE, 
                                    ADDR_STS, DTE_CONFIRMED, UPDATE_SOURCE, ADDR_TYPE, START_DTE, END_DTE, 
                                    YR_START_MON_DAY, YR_END_MON_DAY, STOP_ADDR_MAIL, ADDR_PRIVATE, ATTENTION_LINE, 
                                    ChangeUser, ChangeJob, ChangeTime)
            SELECT DISTINCT nm.AppID, nam.AppID, acd.AppID, i.ID_NUM, i.ADDR_CDE, 
                    i.ADDR_STS, i.DTE_CONFIRMED, i.UPDATE_SOURCE, i.ADDR_TYPE, i.START_DTE, i.END_DTE, 
                    i.YR_START_MON_DAY, i.YR_END_MON_DAY, ISNULL(i.STOP_ADDR_MAIL, 'N'), ISNULL(i.ADDR_PRIVATE, 'N'), i.ATTENTION_LINE, 
                    ISNULL(i.USER_NAME, suser_sname()), ISNULL(i.JOB_NAME, 'J1_SetAddress'), ISNULL(i.JOB_TIME, sysdatetime())
                FROM @ADDRESS_MASTER i
                JOIN NewAddrMstr nam ON ISNULL(i.ADDR_LINE_1, '') = ISNULL(nam.ADDR_LINE_1, '')
                            AND ISNULL(i.ADDR_LINE_2, '') = ISNULL(nam.ADDR_LINE_2, '')
                            AND ISNULL(i.ADDR_LINE_3, '') = ISNULL(nam.ADDR_LINE_3, '')
                            AND ISNULL(i.CITY, '') = ISNULL(nam.CITY, '')
                            AND ISNULL(i.STATE, '') = ISNULL(nam.STATE, '')
                            AND ISNULL(i.ZIP, '') = ISNULL(nam.PostalCode, '')
                            AND ISNULL(i.COUNTRY, '') = ISNULL(nam.COUNTRY, '')
                            AND ISNULL(i.COUNTY, '') = ISNULL(nam.COUNTY, '')
                            AND ISNULL(i.LOCALITY, '') = ISNULL(nam.LOCALITY, '')
                JOIN DBO.NameMaster nm ON nm.ID_NUM = i.ID_NUM
                JOIN DBO.AddressCodeDef acd ON i.ADDR_CDE = acd.AddressCode
                LEFT OUTER JOIN DBO.NameAddressMaster na ON na.ID_NUM = i.ID_NUM AND na.ADDR_CDE = i.ADDR_CDE
                WHERE na.APPID IS NULL;
        END
    END

IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER WHERE OldAddressMasterAppID IS NOT NULL)
    BEGIN
    -- See if the old AddressMaster row is still used.  If not, delete the old row.
    IF (SELECT COUNT(*) FROM DBO.NameAddressMaster nam
        JOIN @ADDRESS_MASTER AM ON nam.AddressMasterAppID = AM.OldAddressMasterAppID) = 0
        BEGIN
        DELETE FROM DBO.AddressMaster
          FROM DBO.AddressMaster
          JOIN @ADDRESS_MASTER AM ON AddressMaster.AppID = AM.OldAddressMasterAppID;
        END
    END

IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER WHERE NameAddressMasterAppID IS NULL)
    BEGIN
    UPDATE AM
       SET AM.NameAddressMasterAppID = nam.AppID
      FROM @ADDRESS_MASTER AM
      JOIN NameAddressMaster nam ON AM.ID_NUM = nam.ID_NUM AND AM.ADDR_CDE = nam.ADDR_CDE;
    END

SET @PROCEDURE_PART = 'Check AddressMaster non-key columns';
IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER i
        JOIN DBO.NameAddressMaster nam ON i.NameAddressMasterAppID = nam.APPID
        JOIN DBO.AddressMaster d ON nam.AddressMasterAppID = d.AppID
        WHERE ISNULL(i.ADDR_LINE_1, '') = ISNULL(d.ADDR_LINE_1, '') 
          AND ISNULL(i.ADDR_LINE_2, '') = ISNULL(d.ADDR_LINE_2, '') 
          AND ISNULL(i.ADDR_LINE_3, '') = ISNULL(d.ADDR_LINE_3, '') 
          AND ISNULL(i.CITY, '') = ISNULL(d.CITY, '') 
          AND ISNULL(i.STATE, '') = ISNULL(d.STATE, '') 
          AND ISNULL(i.ZIP, '') = ISNULL(d.PostalCode, '') 
          AND ISNULL(i.COUNTRY, '') = ISNULL(d.COUNTRY, '') 
          AND ISNULL(i.COUNTY, '') = ISNULL(d.COUNTY, '') 
          AND ISNULL(i.LOCALITY, '') = ISNULL(d.LOCALITY, '')
          AND (ISNULL(i.ZIP5, '') <> ISNULL(d.ZIP5, '')
            OR ISNULL(i.ZIP4, '') <> ISNULL(d.ZIP4, '')
            OR ISNULL(i.FIPS_5_1_POST_CDE, '') <> ISNULL(d.FIPS_5_1_POST_CDE, '')
            OR ISNULL(i.POSTNET_BARCDE_ZIP, '') <> ISNULL(d.POSTNET_BARCDE_ZIP, '')
            OR ISNULL(i.USPS_VALIDATE_DTE, '01-01-1900') <> ISNULL(d.USPS_VALIDATE_DTE, '')
            OR ISNULL(i.CASS_STS, 'U') <> ISNULL(d.CASS_STS, 'U')))
    BEGIN
    SET @PROCEDURE_PART = 'Update AddressMaster non-key columns';
    -- There are rows that the user has updated non-AddressMaster key columns, and the key columns have not been updated
    -- Just update the AddressMaster rows with these other values
    UPDATE AddressMaster
       SET AddressMaster.ZIP5 = CASE WHEN LEN(i.ZIP) > 4 AND i.COUNTRY = 'US' THEN LEFT(LTRIM(RTRIM(i.ZIP)),5) ELSE NULL END,
           AddressMaster.ZIP4 = CASE WHEN LEN(i.ZIP) > 8 AND i.COUNTRY = 'US' THEN RIGHT(LTRIM(RTRIM(i.ZIP)),4) ELSE NULL END,
           AddressMaster.FIPS_5_1_POST_CDE= i.FIPS_5_1_POST_CDE,
           AddressMaster.POSTNET_BARCDE_ZIP= i.POSTNET_BARCDE_ZIP,
           AddressMaster.USPS_VALIDATE_DTE= i.USPS_VALIDATE_DTE,
           AddressMaster.CASS_STS = i.CASS_STS,
           ChangeUser = ISNULL(i.USER_NAME, suser_sname()), 
           ChangeJob = ISNULL(i.JOB_NAME, 'J1_SetAddress'), 
           ChangeTime = ISNULL(i.JOB_TIME, sysdatetime())
      FROM DBO.AddressMaster
      JOIN DBO.NameAddressMaster nam ON AddressMaster.AppID = nam.AddressMasterAppID
      JOIN @ADDRESS_MASTER i ON nam.ID_NUM = i.ID_NUM AND nam.ADDR_CDE = i.ADDR_CDE
     WHERE ISNULL(i.ADDR_LINE_1, '') = ISNULL(AddressMaster.ADDR_LINE_1, '') 
      AND ISNULL(i.ADDR_LINE_2, '') = ISNULL(AddressMaster.ADDR_LINE_2, '') 
      AND ISNULL(i.ADDR_LINE_3, '') = ISNULL(AddressMaster.ADDR_LINE_3, '') 
      AND ISNULL(i.CITY, '') = ISNULL(AddressMaster.CITY, '') 
      AND ISNULL(i.STATE, '') = ISNULL(AddressMaster.STATE, '') 
      AND ISNULL(i.ZIP, '') = ISNULL(AddressMaster.PostalCode, '') 
      AND ISNULL(i.COUNTRY, '') = ISNULL(AddressMaster.COUNTRY, '') 
      AND ISNULL(i.COUNTY, '') = ISNULL(AddressMaster.COUNTY, '') 
      AND ISNULL(i.LOCALITY, '') = ISNULL(AddressMaster.LOCALITY, '')
      AND (ISNULL(i.ZIP5, '') <> ISNULL(AddressMaster.ZIP5, '')
        OR ISNULL(i.ZIP4, '') <> ISNULL(AddressMaster.ZIP4, '')
        OR ISNULL(i.FIPS_5_1_POST_CDE, '') <> ISNULL(AddressMaster.FIPS_5_1_POST_CDE, '')
        OR ISNULL(i.POSTNET_BARCDE_ZIP, '') <> ISNULL(AddressMaster.POSTNET_BARCDE_ZIP, '')
        OR ISNULL(i.USPS_VALIDATE_DTE, '01-01-1900') <> ISNULL(AddressMaster.USPS_VALIDATE_DTE, '')
        OR ISNULL(i.CASS_STS, 'U') <> ISNULL(AddressMaster.CASS_STS, 'U'));
    END

SET @PROCEDURE_PART = 'Update NameAddressMaster non-key columns';
-- For other address columns, simply update the NameAddressMaster columns.
UPDATE DBO.NameAddressMaster
   SET NameAddressMaster.ADDR_STS = i.ADDR_STS,
        NameAddressMaster.DTE_CONFIRMED = i.DTE_CONFIRMED,
        NameAddressMaster.UPDATE_SOURCE = i.UPDATE_SOURCE,
        NameAddressMaster.ADDR_TYPE = i.ADDR_TYPE,
        NameAddressMaster.START_DTE = i.START_DTE,
        NameAddressMaster.END_DTE = i.END_DTE,
        NameAddressMaster.YR_START_MON_DAY = i.YR_START_MON_DAY,
        NameAddressMaster.YR_END_MON_DAY = i.YR_END_MON_DAY,
        NameAddressMaster.STOP_ADDR_MAIL = ISNULL(i.STOP_ADDR_MAIL, 'N'),
        NameAddressMaster.ADDR_PRIVATE = ISNULL(i.ADDR_PRIVATE, 'N'),
        NameAddressMaster.ATTENTION_LINE = i.ATTENTION_LINE,
        NameAddressMaster.ChangeUser = ISNULL(i.USER_NAME, suser_sname()), 
        NameAddressMaster.ChangeJob = ISNULL(i.JOB_NAME, 'J1_SetAddress'), 
        NameAddressMaster.ChangeTime = ISNULL(i.JOB_TIME, sysdatetime())
  FROM DBO.NameAddressMaster
  JOIN @ADDRESS_MASTER i ON NameAddressMaster.ID_NUM = i.ID_NUM AND NameAddressMaster.ADDR_CDE = i.ADDR_CDE;

SET @PROCEDURE_PART = 'Check UDEFs';
IF NOT EXISTS (SELECT 1 FROM NameAddressMaster_UDF d JOIN @ADDRESS_MASTER i ON i.NameAddressMasterAppID = d.APPID)
    BEGIN
    SET @PROCEDURE_PART = 'Create AddressMaster_UDF';
    -- UDF row does not exist.  Create it with just the AppID, ID_NUM, ADDR_CDE.  The other columns will then be updated.
    INSERT INTO DBO.NameAddressMaster_UDF (AppID, ID_NUM, ADDR_CDE) 
        SELECT NameAddressMasterAppID, ID_NUM, ADDR_CDE
            FROM @ADDRESS_MASTER;
    END

-- Handle updated NameAddressMaster_UDF columns
IF EXISTS (SELECT 1 FROM @ADDRESS_MASTER i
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
    EXISTS (SELECT 1 FROM @ADDRESS_MASTER i
            JOIN DBO.NameAddressMaster_UDF d ON i.ID_NUM = d.ID_NUM AND i.ADDR_CDE = d.ADDR_CDE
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
    SET @PROCEDURE_PART = 'Update AddressMaster_UDF columns';
   -- Now update the UDF rows with all the UDEF column updates
    UPDATE DBO.NameAddressMaster_UDF
       SET NameAddressMaster_UDF.ID_NUM = NULLIF(rtrim(i.ID_NUM), ''),
           NameAddressMaster_UDF.UDEF_1A_1 = NULLIF(rtrim(i.UDEF_1A_1), ''),
           NameAddressMaster_UDF.UDEF_1A_2 = NULLIF(rtrim(i.UDEF_1A_2), ''),
           NameAddressMaster_UDF.UDEF_1A_3 = NULLIF(rtrim(i.UDEF_1A_3), ''),
           NameAddressMaster_UDF.UDEF_2A_1 = NULLIF(rtrim(i.UDEF_2A_1), ''),
           NameAddressMaster_UDF.UDEF_2A_2 = NULLIF(rtrim(i.UDEF_2A_2), ''),
           NameAddressMaster_UDF.UDEF_3A_1 = NULLIF(rtrim(i.UDEF_3A_1), ''),
           NameAddressMaster_UDF.UDEF_3A_2 = NULLIF(rtrim(i.UDEF_3A_2), ''),
           NameAddressMaster_UDF.UDEF_5A_1 = NULLIF(rtrim(i.UDEF_5A_1), ''),
           NameAddressMaster_UDF.UDEF_10A_1 = NULLIF(rtrim(i.UDEF_10A_1), ''),
           NameAddressMaster_UDF.UDEF_11_2N_1 = ISNULL(i.UDEF_11_2N_1, 0),
           NameAddressMaster_UDF.UDEF_ID_1 = NULLIF(i.UDEF_ID_1, 0),
           NameAddressMaster_UDF.UDEF_DTE = i.UDEF_DTE
      FROM NameAddressMaster_UDF
      JOIN @ADDRESS_MASTER i ON NameAddressMaster_UDF.AppID = i.NameAddressMasterAppID
     WHERE ISNULL(i.UDEF_1A_1, '') <> ISNULL(NameAddressMaster_UDF.UDEF_1A_1, '') OR
           ISNULL(i.UDEF_1A_2, '') <> ISNULL(NameAddressMaster_UDF.UDEF_1A_2, '') OR
           ISNULL(i.UDEF_1A_3, '') <> ISNULL(NameAddressMaster_UDF.UDEF_1A_3, '') OR
           ISNULL(i.UDEF_2A_1, '') <> ISNULL(NameAddressMaster_UDF.UDEF_2A_1, '') OR
           ISNULL(i.UDEF_2A_2, '') <> ISNULL(NameAddressMaster_UDF.UDEF_2A_2, '') OR
           ISNULL(i.UDEF_3A_1, '') <> ISNULL(NameAddressMaster_UDF.UDEF_3A_1, '') OR
           ISNULL(i.UDEF_3A_2, '') <> ISNULL(NameAddressMaster_UDF.UDEF_3A_2, '') OR
           ISNULL(i.UDEF_5A_1, '') <> ISNULL(NameAddressMaster_UDF.UDEF_5A_1, '') OR
           ISNULL(i.UDEF_10A_1, '') <> ISNULL(NameAddressMaster_UDF.UDEF_10A_1, '') OR
           ISNULL(i.UDEF_11_2N_1, 0) <> ISNULL(NameAddressMaster_UDF.UDEF_11_2N_1, 0) OR
           ISNULL(i.UDEF_ID_1, 0) <> ISNULL(NameAddressMaster_UDF.UDEF_ID_1, 0) OR
           ISNULL(i.UDEF_DTE, '1-1-1900') <> ISNULL(NameAddressMaster_UDF.UDEF_DTE, '1-1-1900');
    END

-- Finally, add a row to ADDRESS_HISTORY
INSERT INTO DBO.ADDRESS_HISTORY 
    (ID_NUM, ADDR_CDE, ARCHIVE_JOB_TIM, ARCHIVE_JOB_NAME, ARCHIVE_USER_NAME, ADDR_STS, DTE_CONFIRMED, UPDATE_SOURCE, ADDR_TYPE, START_DTE,
    END_DTE, YR_START_MON_DAY, YR_END_MON_DAY, STOP_ADDR_MAIL, ADDR_PRIVATE, ATTENTION_LINE, ADDR_LINE_1, ADDR_LINE_2, ADDR_LINE_3, CITY,
    STATE, ZIP, COUNTRY, COUNTY, LOCALITY, FIPS_5_1_POST_CDE, POSTNET_BARCDE_ZIP, USPS_VALIDATE_DTE, 
    AddressMasterAppid, USER_NAME, JOB_NAME, JOB_TIME) 
    SELECT am.ID_NUM, am.ADDR_CDE, CURRENT_TIMESTAMP, 'J1_SetAddress', am.USER_NAME, am.ADDR_STS, am.DTE_CONFIRMED, am.UPDATE_SOURCE, am.ADDR_TYPE, am.START_DTE,
        am.END_DTE, am.YR_START_MON_DAY, am.YR_END_MON_DAY, am.STOP_ADDR_MAIL, am.ADDR_PRIVATE, am.ATTENTION_LINE, am.ADDR_LINE_1, am.ADDR_LINE_2,
        am.ADDR_LINE_3, left(am.CITY, 25), am.STATE, left(am.ZIP, 12), am.COUNTRY, am.COUNTY, am.LOCALITY, am.FIPS_5_1_POST_CDE, am.POSTNET_BARCDE_ZIP, am.USPS_VALIDATE_DTE,
        am2.AppID, am.USER_NAME, am.JOB_NAME, am.JOB_TIME
        FROM @ADDRESS_MASTER am
        LEFT OUTER JOIN DBO.NameAddressMaster nam ON am.NameAddressMasterAppID = nam.AppID
        LEFT OUTER JOIN DBO.AddressMaster am2 ON nam.AddressMasterAppID = am2.AppID;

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
            + ' Severity: ' + ISNULL(Cast(Error_Severity()as varchar(10)),'UNK') + @cr
            + ' State:    ' + ISNULL(Cast(Error_State() as varchar(10)),'UNK') + @cr
            + ' Procedure: ' + ISNULL(Error_Procedure(),'None.') + @cr
            +' Line #:    ' + ISNULL(Cast(Error_Line() as varchar(10)),'UNK');
        END
    ELSE       
        BEGIN
        SELECT @ERRMSG = 'Error(' + ISNULL(Cast(Error_Number() AS varchar(10)),'Undefined') + '): ' + ISNULL(Error_Message(),'Undefined error message') + @cr
            + ' Severity: ' + ISNULL(Cast(Error_Severity()as varchar(10)),'UNK') + @cr
            + ' State:    ' + ISNULL(Cast(Error_State() as varchar(10)),'UNK') + @cr
            + ' Procedure: ' + ISNULL(Error_Procedure(),'None.') + @cr
            +' Line #:    ' + ISNULL(Cast(Error_Line() as varchar(10)),'UNK');
        END
    RAISERROR( @errmsg, @sev, 2 );
    EXECUTE ERROR_LOG$CATCH @PROCNAME, @PROCEDURE_PART, @ERRNO, @ERRMSG, @DBNAME, @ERROR_SEVERITY_NO, @ERROR_LINE_NO, @ERROR_STATE_NO;
    RETURN -1;
END CATCH;
END
GO

