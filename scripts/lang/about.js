const fixed_trans = {
    en: {
        home: `Home`,
        collection: `Collection`,
        about: `About`,
        contact: `Contact`,
        search_placeholder: `Enter page name...`,
        // the toggle names the language you switch TO first
        lang_toggle: `Vie | Eng`,
    },
    vi: {
        home: `Trang Chủ`,
        collection: `Bộ Sưu Tập`,
        about: `Giới Thiệu`,
        contact: `Liên Hệ`,
        search_placeholder: `Nhập tên trang...`,
        lang_toggle: `Eng | Vie`,
    }
};

const main_trans = {
    en: {
        title: `About Me`,

        // first block: about me (the pronunciation is Southern Vietnamese, in IPA)
        given_name: `<strong>Given Name:</strong> Nhan Nhựt Hưng <span class="ipa" lang="vi-fonipa">/ɲaːŋ˧˧ ɲɨk̚˨˩˨ hɨŋ˧˧/</span>`,
        english_name: `<strong>English Name:</strong> Howl Nhan <span class="ipa" lang="en-fonipa">/haʊl njɑːn/</span> (from <em>Howl's Moving Castle</em>)`,
        nationality: `<strong>Nationality:</strong> Vietnamese`,

        // second block: background
        master: `<strong>Master of Science:</strong> Mathematics at Carleton University`,
        master_supervisor: `Supervisor: Emmanuel Lorin`,
        bachelor: `<strong>Bachelor of Mathematics Honours:</strong> Concentration in Applied Analysis at Carleton University`,
        honours_project: `Honours Project: <a href="pdf/math/honours-project.pdf" target="_blank" rel="noopener">Madelung's Fluid: The Bridge between Nonlinear Schrödinger and Korteweg-de Vries Equations</a>`,
        supervisor: `Supervisor: Dave Amundsen`,

        // links for looking through my skills and experience (moved from the contact page)
        review_intro: `Here is more about my skills and experience on the following sites:`,
        review_resume: `Resume`,   // the button's PDF icon already says it is a PDF
    },
    vi: {
        title: `Bản Thân`,

        given_name: `<strong>Tên Khai Sinh:</strong> Nhan Nhựt Hưng `,
        // how Vietnamese speakers say it ("Hao Nhan"), in the same Southern IPA as the given name
        english_name: `<strong>Tên Tiếng Anh:</strong> Howl Nhan <span class="ipa" lang="vi-fonipa">/haːw˧˧ ɲaːŋ˧˧/</span> (từ phim <em>Lâu Đài Bay Của Pháp Sư Howl</em>)`,
        nationality: `<strong>Quốc Tịch:</strong> Việt Nam`,

        master: `<strong>Thạc Sĩ Khoa Học:</strong> Toán học tại Đại học Carleton`,
        master_supervisor: `Giảng Viên Hướng Dẫn: Emmanuel Lorin`,
        bachelor: `<strong>Cử Nhân Toán Học (Danh Dự):</strong> chuyên ngành Giải Tích Ứng Dụng tại Đại học Carleton`,
        honours_project: `Khóa Luận Danh Dự: <a href="pdf/math/honours-project.pdf" target="_blank" rel="noopener">Madelung's Fluid: The Bridge between Nonlinear Schrödinger and Korteweg-de Vries Equations</a>`,
        supervisor: `Giảng Viên Hướng Dẫn: Dave Amundsen`,

        review_intro: `Bạn có thể xem qua kỹ năng và kinh nghiệm của mình trên các trang sau:`,
        review_resume: `Sơ yếu lý lịch`,
    }
};

let currentLang = localStorage.getItem('language') || "en"; // Default to English if no language is stored

function toggleLanguage() {
    currentLang = currentLang === "en" ? "vi" : "en"; // Toggle between English and Vietnamese
    localStorage.setItem('language', currentLang); // Save the current language in localStorage
    updateHeaderTips();   // header hover captions, scripts/theme.js
    
    updatePageLanguage(currentLang);
}

// Look up a key in main_trans first (page content), then fixed_trans (shared nav/UI).
function getTranslation(lang, key) {
    if (typeof main_trans !== "undefined" && main_trans[lang] && main_trans[lang][key] != null) {
        return main_trans[lang][key];
    }
    if (typeof fixed_trans !== "undefined" && fixed_trans[lang] && fixed_trans[lang][key] != null) {
        return fixed_trans[lang][key];
    }
    return null;
}

// Auto-discover every element tagged with data-i18n* and translate it.
// data-i18n -> innerHTML, data-i18n-placeholder -> placeholder, data-i18n-title -> title.
function updatePageLanguage(currentLang) {
    document.querySelectorAll("[data-i18n]").forEach(el => {
        const value = getTranslation(currentLang, el.dataset.i18n);
        if (value != null) el.innerHTML = value;
    });
    document.querySelectorAll("[data-i18n-placeholder]").forEach(el => {
        const value = getTranslation(currentLang, el.dataset.i18nPlaceholder);
        if (value != null) el.placeholder = value;
    });
    document.querySelectorAll("[data-i18n-title]").forEach(el => {
        const value = getTranslation(currentLang, el.dataset.i18nTitle);
        if (value != null) el.title = value;
    });

    if (window.MathJax) {
        MathJax.Hub.Queue(["Typeset", MathJax.Hub]);
    }
}

document.addEventListener("DOMContentLoaded", function() {
    updatePageLanguage(currentLang);
});