const translations = {
    heading: {
        en: "United Arab Emirates",
        vi: "Các Tiểu Vương Quốc Ả Rập Thống Nhất"
    }
};

//#region input info
const imagePath = (name, side) => (
    `../images/collection/uae/${name}-${side}.jpg`
);
const obverse = { en: "Obverse", vi: "Trước" };
const reverse = { en: "Reverse", vi: "Sau" };
const altInfo = (denom, currencyEng, currencyViet, sideEng, sideViet) => ({
    en: `${sideEng} of ${denom} ${currencyEng} Bill`,
    vi: `Mặt ${sideViet} Tờ ${denom} ${currencyViet}`
});

const currencyInfo = (denomEng, denomViet, currencyEng, currencyViet) => ({ 
    en: `${denomEng} Emirati ${currencyEng}`,  
    vi: `${denomViet} ${currencyViet} Các Tiểu Vương Quốc Ả Rập Thống Nhất` 
});
const issuer   = { en: "Central Bank of the United Arab Emirates", vi: "Ngân Hàng Trung Ương Các Tiểu Vương Quốc Ả Rập Thống Nhất" };
const standardType = { en: "Circulating Standard Banknote", vi: "Tiền Tiêu Chuẩn Còn Đang Lưu Hành" };
//#endregion

// Page order, newest first. "|" draws a solid line between banknotes, ":" a dashed one.
const layout = "3 2 | 1";

const images = [null];
const slideshowInfo = [null];

//#region 1 - 10 dirham
images.push([
    {
        src: imagePath("2003-2018/10-dirham", "f"),
        alt: altInfo("10", "Dirhams", "Dirham", "Front", "trước"),
        description: obverse
    },
    {
        src: imagePath("2003-2018/10-dirham", "b"),
        alt: altInfo("10", "Dirhams", "Dirham", "Back", "sau"),
        description: reverse
    }
]);
slideshowInfo.push(
    {
        title: currencyInfo("10", "10", "Dirhams", "Dirham"),
        issuer: { 
            en: issuer.en, 
            vi: issuer.vi 
        },
        year: "1438 (2017)",
        type: { 
            en: standardType.en, 
            vi: standardType.vi 
        },
        size: "147 \u00D7 62 mm",
        reference: refLink("P-27 2017", "https://banknote.ws/COLLECTION/countries/ASI/UAE/UAE0027.htm#2017"),
        new: true,
    }
);
//#endregion

//#region 2 - 5 dirham
images.push([
    {
        src: imagePath("2021/5-dirham", "f"),
        alt: altInfo("5", "Dirhams", "Dirham", "Front", "trước"),
        description: obverse
    },
    {
        src: imagePath("2021/5-dirham", "b"),
        alt: altInfo("5", "Dirhams", "Dirham", "Back", "sau"),
        description: reverse
    }
]);
slideshowInfo.push(
    {
        title: currencyInfo("5", "5", "Dirhams", "Dirham"),
        issuer: { 
            en: issuer.en, 
            vi: issuer.vi 
        },
        year: "1443 (2022)",
        type: { 
            en: standardType.en, 
            vi: standardType.vi 
        },
        size: "143 \u00D7 66 mm",
        reference: refLink("P-W36 2022", "https://banknote.ws/COLLECTION/countries/ASI/UAE/UAEW0036.htm"),
    }
);
//#endregion

//#region 3 - 10 dirham
images.push([
    {
        src: imagePath("2021/10-dirham", "f"),
        alt: altInfo("10", "Dirhams", "Dirham", "Front", "trước"),
        description: obverse
    },
    {
        src: imagePath("2021/10-dirham", "b"),
        alt: altInfo("10", "Dirhams", "Dirham", "Back", "sau"),
        description: reverse
    }
]);
slideshowInfo.push(
    {
        title: currencyInfo("10", "10", "Dirhams", "Dirham"),
        issuer: { 
            en: issuer.en, 
            vi: issuer.vi 
        },
        year: "1443 (2022)",
        type: { 
            en: standardType.en, 
            vi: standardType.vi 
        },
        size: "147 \u00D7 66 mm",
        reference: refLink("P-W37 2022", "https://banknote.ws/COLLECTION/countries/ASI/UAE/UAEW0037.htm"),
    }
);
//#endregion