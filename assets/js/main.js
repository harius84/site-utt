(function () {
  var toggle = document.getElementById("nav-toggle");
  var nav = document.getElementById("nav");
  if (toggle && nav) {
    nav.querySelectorAll("a").forEach(function (link) {
      link.addEventListener("click", function () {
        toggle.checked = false;
      });
    });
  }

  document.querySelectorAll(".appt").forEach(function (form) {
    form.addEventListener("submit", function (event) {
      event.preventDefault();
      var nameInput = form.querySelector("[name=name]");
      var phoneInput = form.querySelector("[name=phone]");
      var commentInput = form.querySelector("[name=comment]");
      var error = form.querySelector(".appt__error");
      var name = nameInput.value.trim();
      var phone = phoneInput.value.trim();
      var comment = commentInput.value.trim();
      if (!name || !phone) {
        error.hidden = false;
        if (!name) {
          nameInput.focus();
        } else {
          phoneInput.focus();
        }
        return;
      }
      error.hidden = true;
      var text = "Здравствуйте, меня зовут " + name + ". Телефон: " + phone + ".";
      if (comment) {
        text += " " + comment;
      }
      var url = "https://wa.me/" + form.getAttribute("data-whatsapp") + "?text=" + encodeURIComponent(text);
      window.open(url, "_blank", "noopener,noreferrer");
    });
  });
})();
