const translations = {
    heading: {
        en: "England",
        vi: "Anh Quốc"
    }
};

//#region input info
const imagePath = (name, side) => (
    `../images/collection/england/${name}-${side}.jpg`
);
const obverse = { en: "Obverse", vi: "Trước" };
const reverse = { en: "Reverse", vi: "Sau" };
const altInfo = (denom, currencyEng, currencyViet, sideEng, sideViet) => ({
    en: `${sideEng} of ${denom} ${currencyEng} Bill`,
    vi: `Mặt ${sideViet} Tờ ${denom} ${currencyViet}`
});

const currencyInfo = (denomEng, denomViet, currencyEng, currencyViet) => ({ 
    en: `${denomEng} English ${currencyEng}`,  
    vi: `${denomViet} ${currencyViet} Anh` 
});
const issuer   = { en: "Bank Of England", vi: "Ngân Hàng Anh" };
const standInType = { en: "Circulating Standard Banknote", vi: "Tiền Tiêu Chuẩn Còn Đang Lưu Hành" };

const ibnsLink = `<a href="https://www.theibns.org/joomla/index.php?option=com_content&view=article&id=138&Itemid=51" target="_blank" class="custom-link">IBNS</a>`;
//#endregion

// Page order, newest first. "|" draws a solid line between banknotes, ":" a dashed one.
const layout = "1";

const images = [null];
const slideshowInfo = [null];

//#region 1 - 5 pound
images.push([
    {
        src: imagePath("2015/5-pound", "f"),
        alt: altInfo("5", "Pounds", "Bảng", "Front", "trước"),
        description: obverse
    },
    {
        src: imagePath("2015/5-pound", "b"),
        alt: altInfo("5", "Pounds", "Bảng", "Back", "sau"),
        description: reverse
    }
]);
slideshowInfo.push(
    {
        title: currencyInfo("5", "5", "Pounds", "Bảng"),
        issuer: { 
            en: issuer.en, 
            vi: issuer.vi 
        },
        type: { 
            en: standInType.en, 
            vi: standInType.vi 
        },
        figure: [
            {
                en: "Elizabeth II (1952-2022)",
                vi: "Elizabeth II (1952-2022)"
            },
            {
                en: "Winston Churchill (1874-1965)",
                vi: "Winston Churchill (1874-1965)" 
            }
        ],
        size: "125 \u00D7 65 mm",
        reference: refLink("P-394", "http://www.banknote.ws/COLLECTION/countries/EUR/GBR/GBR0394.htm"),
        note: { 
            en: `2016\'s top 19 banknotes by ${ibnsLink}`, 
            vi: `Top 19 tờ tiền năm 2017 theo ${ibnsLink}` 
        },
        new: true,
    }
);
//#endregion

//#region 2 - 10 pound
images.push([
    {
        src: imagePath("2015/10-pound", "f"),
        alt: altInfo("10", "Pounds", "Bảng", "Front", "trước"),
        description: obverse
    },
    {
        src: imagePath("2015/10-pound", "b"),
        alt: altInfo("10", "Pounds", "Bảng", "Back", "sau"),
        description: reverse
    }
]);
slideshowInfo.push(
    {
        title: currencyInfo("10", "10", "Pounds", "Bảng"),
        issuer: { 
            en: issuer.en, 
            vi: issuer.vi 
        },
        type: { 
            en: standInType.en, 
            vi: standInType.vi 
        },
        figure: [
            {
                en: "Elizabeth II (1952-2022)",
                vi: "Elizabeth II (1952-2022)"
            },
            {
                en: "Jane Austen (1775-1817)",
                vi: "Jane Austen (1775-1817)" 
            }
        ],
        size: "132 \u00D7 69 mm",
        reference: refLink("P-395(1)", "http://www.banknote.ws/COLLECTION/countries/EUR/GBR/GBR0395.htm"),
        note: { 
            en: `2017\'s top 22 banknotes by ${ibnsLink}`, 
            vi: `Top 22 tờ tiền năm 2017 theo ${ibnsLink}` 
        },
    }
);
//#endregion

//#region 3 - 20 pound
images.push([
    {
        src: imagePath("2015/20-pound", "f"),
        alt: altInfo("20", "Pounds", "Bảng", "Front", "trước"),
        description: obverse
    },
    {
        src: imagePath("2015/20-pound", "b"),
        alt: altInfo("20", "Pounds", "Bảng", "Back", "sau"),
        description: reverse
    }
]);
slideshowInfo.push(
    {
        title: currencyInfo("20", "20", "Pounds", "Bảng"),
        issuer: { 
            en: issuer.en, 
            vi: issuer.vi 
        },
        type: { 
            en: standInType.en, 
            vi: standInType.vi 
        },
        figure: [
            {
                en: "Elizabeth II (1952-2022)",
                vi: "Elizabeth II (1952-2022)"
            },
            {
                en: "Joseph Mallord William Turner (1775-1851)",
                vi: "Joseph Mallord William Turner (1775-1851)" 
            }
        ],
        size: "139 \u00D7 73 mm",
        reference: refLink("P-W396", "http://www.banknote.ws/COLLECTION/countries/EUR/GBR/GBRW2018-20.htm"),
        note: { 
            en: `2020\'s top 24 banknotes by ${ibnsLink}`, 
            vi: `Top 24 tờ tiền năm 2020 theo ${ibnsLink}` 
        },
        new: true,
    }
);
//#endregion