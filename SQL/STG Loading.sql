
CREATE OR ALTER PROCEDURE STG.Load_STG_Incremental
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        /*==============================================
          1. BOOK
        ==============================================*/

        MERGE STG.Book AS T
        USING
        (
            SELECT
                B.BookID,
                B.ISBN,
                UPPER(LTRIM(RTRIM(B.BookTitle))) AS BookTitle,
                B.CategoryID,
                UPPER(LTRIM(RTRIM(C.CategoryName))) AS CategoryName,
                LTRIM(RTRIM(C.Description)) AS Description,
                B.Price,
                B.IsNew
            FROM ODS.Book B
            LEFT JOIN ODS.Categories C
                ON B.CategoryID = C.CategoryID
            WHERE B.IsNew IN (1,2,3)
        ) AS S
        ON T.BookID = S.BookID

        WHEN MATCHED THEN
            UPDATE SET
                T.ISBN = S.ISBN,
                T.BookTitle = S.BookTitle,
                T.CategoryID = S.CategoryID,
                T.CategoryName = S.CategoryName,
                T.Description = S.Description,
                T.Price = S.Price,
                T.IsNew = S.IsNew

        WHEN NOT MATCHED BY TARGET AND S.IsNew <> 3 THEN
            INSERT
            (
                BookID, ISBN, BookTitle, CategoryID,
                CategoryName, Description, Price, IsNew
            )
            VALUES
            (
                S.BookID, S.ISBN, S.BookTitle, S.CategoryID,
                S.CategoryName, S.Description, S.Price, S.IsNew
            );


        /*==============================================
          2. PROMOTION PACKAGES
        ==============================================*/

        MERGE STG.PromotionPackages AS T
        USING
        (
            SELECT DISTINCT
                PromotionID,
                UPPER(LTRIM(RTRIM(PromotionCode))) AS PromotionCode,
                UPPER(LTRIM(RTRIM(PromotionName))) AS PromotionName,
                IsNew
            FROM ODS.Promotions
            WHERE IsNew IN (1,2,3)
        ) AS S
        ON T.PromotionID = S.PromotionID

        WHEN MATCHED THEN
            UPDATE SET
                T.PromotionCode = S.PromotionCode,
                T.PromotionName = S.PromotionName,
                T.IsNew = S.IsNew

        WHEN NOT MATCHED BY TARGET AND S.IsNew <> 3 THEN
            INSERT
            (
                PromotionID, PromotionCode, PromotionName, IsNew
            )
            VALUES
            (
                S.PromotionID, S.PromotionCode, S.PromotionName, S.IsNew
            );


        /*==============================================
          3. PROMOTION BENEFITS
        ==============================================*/

        MERGE STG.PromotionBenefits AS T
        USING
        (
            SELECT
                PromotionBenefitID,
                PromotionID,
                UPPER(LTRIM(RTRIM(BenefitCode))) AS BenefitCode,
                UPPER(LTRIM(RTRIM(BenefitName))) AS BenefitName,
                DiscountPercent,
                IsNew
            FROM ODS.Promotions
            WHERE IsNew IN (1,2,3)
        ) AS S
        ON T.PromotionBenefitID = S.PromotionBenefitID

        WHEN MATCHED THEN
            UPDATE SET
                T.PromotionID = S.PromotionID,
                T.BenefitCode = S.BenefitCode,
                T.BenefitName = S.BenefitName,
                T.DiscountPercent = S.DiscountPercent,
                T.IsNew = S.IsNew

        WHEN NOT MATCHED BY TARGET AND S.IsNew <> 3 THEN
            INSERT
            (
                PromotionBenefitID, PromotionID,
                BenefitCode, BenefitName, DiscountPercent, IsNew
            )
            VALUES
            (
                S.PromotionBenefitID, S.PromotionID,
                S.BenefitCode, S.BenefitName, S.DiscountPercent, S.IsNew
            );


        /*==============================================
          4. PAYMENT METHOD
        ==============================================*/

        INSERT INTO STG.PaymentMethod (PaymentMethod)
        SELECT DISTINCT
            COALESCE(
                NULLIF(UPPER(LTRIM(RTRIM(PaymentMethod))), ''),
                'UNKNOWN'
            )
        FROM ODS.Sales
        WHERE IsNew IN (1,2)
          AND NOT EXISTS
          (
              SELECT 1
              FROM STG.PaymentMethod T
              WHERE T.PaymentMethod =
                    COALESCE(
                        NULLIF(UPPER(LTRIM(RTRIM(ODS.Sales.PaymentMethod))), ''),
                        'UNKNOWN'
                    )
          );


        /*==============================================
          5. SALES
        ==============================================*/

        MERGE STG.Sales AS T
        USING
        (
            SELECT
                SalesLineID,
                SaleID,
                ReceiptNumber,
                LineNumber,
                BookID,
                CAST(SaleDate AS DATE) AS SaleDate,
                COALESCE(
                    NULLIF(UPPER(LTRIM(RTRIM(PaymentMethod))), ''),
                    'UNKNOWN'
                ) AS PaymentMethod,
                Quantity,
                UnitPrice,
                COALESCE(DiscountAmount, 0) AS DiscountAmount,
                PromotionID,
                IsNew
            FROM ODS.Sales
            WHERE IsNew IN (1,2,3)
        ) AS S
        ON T.SalesLineID = S.SalesLineID

        WHEN MATCHED THEN
            UPDATE SET
                T.SaleID = S.SaleID,
                T.ReceiptNumber = S.ReceiptNumber,
                T.LineNumber = S.LineNumber,
                T.BookID = S.BookID,
                T.SaleDate = S.SaleDate,
                T.PaymentMethod = S.PaymentMethod,
                T.Quantity = S.Quantity,
                T.UnitPrice = S.UnitPrice,
                T.DiscountAmount = S.DiscountAmount,
                T.PromotionID = S.PromotionID,
                T.IsNew = S.IsNew

        WHEN NOT MATCHED BY TARGET AND S.IsNew <> 3 THEN
            INSERT
            (
                SalesLineID, SaleID, ReceiptNumber, LineNumber,
                BookID, SaleDate, PaymentMethod, Quantity,
                UnitPrice, DiscountAmount, PromotionID, IsNew
            )
            VALUES
            (
                S.SalesLineID, S.SaleID, S.ReceiptNumber, S.LineNumber,
                S.BookID, S.SaleDate, S.PaymentMethod, S.Quantity,
                S.UnitPrice, S.DiscountAmount, S.PromotionID, S.IsNew
            );
		/* Reset ODS change indicators after successful STG load */

		UPDATE ODS.Book
		SET IsNew = 0
		WHERE IsNew IN (1, 2, 3);

		UPDATE ODS.Categories
		SET IsNew = 0
		WHERE IsNew IN (1, 2, 3);

		UPDATE ODS.Promotions
		SET IsNew = 0
		WHERE IsNew IN (1, 2, 3);

		UPDATE ODS.Sales
		SET IsNew = 0
		WHERE IsNew IN (1, 2, 3);

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO
