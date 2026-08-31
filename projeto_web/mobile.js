class MobileNavbar {
    constructor(mobileMenu, navList, navLinks) {
        this.mobileMenu = document.querySelector(mobileMenu);
        this.navList = document.querySelector(navList);
        this.navLinks = document.querySelectorAll(navLinks);
        this.activeClass = "active";

        this.handleClick = this.handleClick.bind(this);
    }

    handleClick()
    {
        if (this.navList)
            this.navList.classList.toggle(this.activeClass);
    }

    addClickEvent()
    {
        if (this.mobileMenu)
            this.mobileMenu.addEventListener("click", this.handleClick);
    }

    init()
    {
        this.addClickEvent();
        return this;
    }
}

const mobileNavbar = new MobileNavbar(
    ".mobile-menu",
    ".menu",
    ".menu li"
);

mobileNavbar.init();

