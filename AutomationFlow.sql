/*===============================================================================================

	NEW HIRE

===============================================================================================*/

/*-----------------------------------------------------------------------------------------------
	DECLARE VARIABLES
-----------------------------------------------------------------------------------------------*/

DECLARE @ORG_POS varchar(10), @Super_Exists bit, @Empl_Exists bit, @IsFaculty bit, @Fac_Exists bit;

-- DECLARE VARIABLES NECESSARY FOR THE J1_InsertName PROCEDURE
DECLARE @USER_NAME varchar(513) = 'ITADMINSYS', @JOB_NAME varchar(30) = 'ADP_Integration', @JOB_TIME datetime = GETDATE(), @NAME_FORMAT char(1) = 'I', @NAME_STS char(1) = 'A', @NAME_TYPE char(1) = 'P', 
	@PARTY_TYPE char(1) = 'P', @DTE_CONFIRMED datetime = GETDATE()

DECLARE @RC int, @ID_NUM int, @LAST_NAME varchar(60), @FIRST_NAME varchar(30), @MIDDLE_NAME varchar (30), @PREFIX varchar(3), @JOINT_PREFIX char(3), @SUFFIX char(3), @TITLE char(30), @BIRTH_NAME char(30), 
	@PREFERRED_NAME char(30), @NICKNAME char(15), @NAME_PRIVATE char(1), @STOP_ALL_MAIL char(1), @UPDATE_SOURCE char(1), @PRIMARY_RESPONSIBL char(2), @SOUNDEX_CDE char(8), @MSM_CURRENT_ADDR char(1), 
	@CURRENT_ADDRESS char(4), @ADDR_CDE_WRK_FLD char(4), @SHOW_ON_WEB char(1), @IS_FERPA_RESTRICTED char(1), @THIRD_PTY_BILL_TYPE_DEF_APPID int, @UDEF_1A_1 char(1), @UDEF_1A_2 char(1), @UDEF_1A_3 char(1), 
	@UDEF_1A_4 char(1), @UDEF_1A_5 char(1), @UDEF_2A_1 char(2), @UDEF_2A_2 char(2), @UDEF_2A_3 char(2), @UDEF_3A_1 char(3), @UDEF_3A_2 char(3), @UDEF_3A_3 char(3), @UDEF_5A_1 char(5), @UDEF_5A_2 char(5), 
	@UDEF_10A_1 char(10), @UDEF_11_2_N_1 numeric(11,2), @UDEF_ID_1 int, @UDEF_ID_2 int, @UDEF_DTE_1 datetime, @UDEF_DTE_2 datetime

-- DECLARE VARIABLES NECESSARY FOR THE J1_SetAddress PROCEDURE
DECLARE @ADDR_CDE varchar(4) = '*LHP', @ADDR_STS char(1) = 'A'

DECLARE @NameAddressMasterAppID int, @ADDR_LINE_1 varchar(60), @ADDR_LINE_2 varchar(60), @ADDR_LINE_3 varchar(60), @ATTENTION_LINE char(45), @CITY varchar(60), @STATE char(2),
	@ZIP varchar(20), @ZIP5 char(5), @ZIP4 char(4), @COUNTRY char(3), @CountryDefinitionAppID int, @COUNTY char(5), @LOCALITY char(4), @CASS_STS varchar(1), @ADDR_TYPE char(1), 
	@START_DTE datetime, @END_DTE datetime, @YR_START_MON_DAY int, @YR_END_MON_DAY int, @STOP_ADDR_MAIL varchar(1), @ADDR_PRIVATE varchar(1), @FIPS_5_1_POST_CDE char(2), @POSTNET_BARCDE_ZIP int, 
	@USPS_VALIDATE_DTE datetime, @LastKnownAddress bit, @UDEF_11_2N_1 numeric(11,2), @UDEF_DTE datetime

-- DECLARE VARIABLES NECESSARY FOR THE J1_SetEmail PROCEDURE
DECLARE @AlternateContactVerificationStatusDefAppID int = -1, @AlternateContactTypeDefAppID int = -1

DECLARE @NameMasterAppID int, @ContactType varchar(10), @EMAIL varchar(1500), @INSTITUTION_EMAIL char(1), @NOTIFICATION_ENABLED char(1), 
	@AlternateContactVerificationStatus varchar(10), @IsActive bit, @IsPreferred bit

-- DECLARE VARIABLES NECESSARY FOR THE J1_SetPhone PROCEDURE
DECLARE @PhoneTypeDefAppID int = -16

DECLARE @NamePhoneMasterAppID int, @PhoneType varchar(10), @PHONE varchar(30), @EXTENSION int, @PHONE_PRIVATE varchar(1), @PHONE_STS varchar(1), @MOBILE_PHONE varchar(30),
	@MOBILE_PHONE_PRIVA varchar(1), @MOBILE_PHONE_STS varchar(1), @DATA_PHONE varchar(30), @DATA_PHONE_STS varchar(1), @FAX_PHONE varchar(30), @FAX_PHONE_STS varchar(1), @PhoneMaskDefAppID int, @SMSCapable bit,
	@PhoneCarrierDefAppID int, @PhoneContactName varchar(45), @PhoneVerificationStatusDefAppID int

-- DECLARE VARIABLES NECESSARY FOR THE HR_InsertBio PROCEDURE
DECLARE @SSN_PRIVATE char(1) = 'N', @Last_Update datetime = GETDATE(), @DECEASED char(1) = 'N', 
	@EMPLOYEE_OF_COLLEG char(1) = 'Y', @SSN_VERIFIED char(1) = 'Y', @SSN_VERIFIED_DATE datetime = GETDATE()

DECLARE @SSN numeric(10,0), @BIRTH_DTE datetime, @GENDER char(1), @CITIZEN_OF varchar(3), 
	@CITIZENSHIP_STS char(1), @MARITAL_STS char(1)

-- DECLARE VARIABLES NECESSARY FOR THE HR_InsertEthnic PROCEDURE
DECLARE @Race nvarchar(20)

-- DECLARE VARIABLES NECESSARY FOR THE HR_InsertEmployee PROCEDURE
DECLARE @StartDate datetime, @FullPart char(1), @Category varchar(20), @Position varchar(30), @GRP varchar(20), @SubGRP varchar(20), @Super int


/*-----------------------------------------------------------------------------------------------
	DECLARE TEMP TABLE
-----------------------------------------------------------------------------------------------*/

IF OBJECT_ID('tempdb..#ADP_NewHire') IS NOT NULL
    DROP TABLE #ADP_NewHire;

CREATE TABLE #ADP_NewHire(
	FirstName varchar(20)
)

WHILE EXISTS (SELECT TOP(1) * FROM etl.HR_NewHire) 
	BEGIN

	INSERT INTO 
		#ADP_NewHire
	SELECT TOP(1)
		*
	FROM
		etl.HR_NewHire



	/*-----------------------------------------------------------------------------------------------
		FUNCTION
		CHECK TO SEE IF POSITION EXISTS
	-----------------------------------------------------------------------------------------------*/
	SET @ORG_POS = macu.HR_CheckPosition_fn(
		@Position
	);

	/*-----------------------------------------------------------------------------------------------
		IF POSITION DOESN'T EXIST
	-----------------------------------------------------------------------------------------------*/
	IF @ORG_POS IS NULL
		BEGIN
		-- SP TO CREATE NEW POSITION
		END;

	/*-----------------------------------------------------------------------------------------------
		FUNCTION
		CHECK TO SEE IF SUPERVISOR EXISTS
	-----------------------------------------------------------------------------------------------*/
	SET @Super_Exists = macu.HR_CheckSupervisor_fn(
		@Super_ID
	);

	/*-----------------------------------------------------------------------------------------------
		IF SUPERVISOR DOESN'T EXIST
	-----------------------------------------------------------------------------------------------*/
	IF @Super_Exists = 0
		BEGIN
		-- SP TO CREATE NEW SUPERVISOR
			-- INSERT INTO SUPERVIS_MAST
		END;

	/*-----------------------------------------------------------------------------------------------
		FUNCTION
		CHECK TO SEE IF THE PERSON EXISTS
	-----------------------------------------------------------------------------------------------*/
	SET @ID_NUM = macu.HR_CheckPerson_fn(
		@SSN,
		@FirstName,
		@MiddleName,
		@LastName,
		@Address,
		@BirthDte,
		@Phone,
		@Email
	);

	/*-----------------------------------------------------------------------------------------------
		IF PERSON DOESN'T EXIST
	-----------------------------------------------------------------------------------------------*/
	IF @ID_NUM IS NULL
		BEGIN
		-- SP TO CREATE PERSON

			-- SP TO INSERT NAME RECORD
				-- J1.InsertName
			-- SP TO ADD BIOGRAPHY RECORD
				-- macu.HR_InsertBio
			-- SP TO ADD PHONE RECORD
				-- J1.SetPhone
			-- SP TO ADD ADDRESS RECORD
				-- J1.SetAddress
			-- SP TO ADD EMAIL RECORD
				-- J1.SetEmail
		END;

	/*-----------------------------------------------------------------------------------------------
		IF PERSON EXISTS
	-----------------------------------------------------------------------------------------------*/
	IF @ID_NUM IS NOT NULL
		BEGIN
		-- SP TO UPDATE PERSON

			-- SP TO UPDATE NAME RECORD
				-- UPDATE NameMaster
				-- INSERT NAME_HISTORY (IF NAME CHANGES)
			-- SP TO UPDATE BIOGRAPHY RECORD
				-- macu.HR_InsertBio
			-- SP TO UPDATE PHONE RECORD
				-- J1.SetPhone
			-- SP TO UPDATE ADDRESS RECORD
				-- J1.SetAddress
			-- SP TO UPDATE EMAIL RECORD
				-- J1.SetEmail
		END;

	/*-----------------------------------------------------------------------------------------------
		SET @ID_NUM TO THE PERSON JUST INSERTED
	-----------------------------------------------------------------------------------------------*/
	SET @ID_NUM = (SELECT TOP(1) ID_NUM FROM NameMaster WHERE JOB_NAME = 'ADP INTEGRATION' ORDER BY JOB_TIME DESC)

	/*-----------------------------------------------------------------------------------------------
		FUNCTION
		CHECK TO SEE IF THE EMPLOYEE EXISTS
	-----------------------------------------------------------------------------------------------*/
	SET @Empl_Exists = macu.HR_CheckEmployee_fn(
		@ID_NUM
	)

	/*-----------------------------------------------------------------------------------------------
		IF EMPLOYEE DOESN'T EXIST
	-----------------------------------------------------------------------------------------------*/
	IF @Empl_Exists = 0
		BEGIN
		-- SP TO CREATE EMPLOYEE RECORD
			-- macu.HR_InsertEmployee
		END;

	/*-------------------------------------------------------------------------------------------
		IF EMPLOYEE EXISTS
	-------------------------------------------------------------------------------------------*/
	IF @Empl_Exists = 1
		BEGIN
		-- SP TO UPDATE EMPLOYEE RECORD
			-- UPDATE EMPL_MAST
			-- UPDATE IND_POS_HISTORY
				-- CREATE NEW RECORD FOR NEW POSITION
				-- INACTIVATE OLD POSITION IF STILL ACTIVE
		END;

	/*---------------------------------------------------------------------------------------
		FUNCTION
		CHECK TO SEE IF EMPLOYEE IS FACULTY
	---------------------------------------------------------------------------------------*/
	/*---------------------------------------------------------------------------------------
		FUNCTION
		CHECK TO SEE IF EMPLOYEE IS IN FACULTY TABLE
	---------------------------------------------------------------------------------------*/

	/*---------------------------------------------------------------------------------------
		IF EMPLOYEE IS FACULTY
	---------------------------------------------------------------------------------------*/

		/*---------------------------------------------------------------------------------------
			IF EMPLOYEE IS NOT IN FACULTY TABLE
		---------------------------------------------------------------------------------------*/		
			-- SP TO INSERT EMPLOYEE INTO FACULTY TABLE
				-- macu.HR_InsertFaculty

			-- *********************** END ***********************



	-- *********************** END ***********************

	TRUNCATE TABLE #ADP_NewHire

	END


