---
meta_id: contacts
title: Контакты и запись
lead: Приём в медицинском центре «СитиКлиник» у метро Коньково. Запись — звонком, в WhatsApp или через форму, которая откроет сообщение врачу.
permalink: /kontakty.html
---

{% assign d = site.data.doctor %}

## Адрес

{{ d.clinic }}  
{{ d.address.full }}

Метро «{{ d.metro }}», {{ d.metro_walk }}. {{ d.clinic_note }}.

## Время

{{ d.hours }}. Время конкретного визита подтверждают при записи.

## Телефон и почта

- Телефон: [{{ d.phone_display }}](tel:{{ d.phone_e164 }})
- WhatsApp: [{{ d.phone_display }}](https://wa.me/{{ d.whatsapp }})
- Почта: [{{ d.email }}](mailto:{{ d.email }})

## Написать

{% include appointment-form.html %}

## Карта

<p><a href="{{ d.map_link }}" rel="noopener noreferrer">Открыть маршрут в Яндекс Картах</a></p>

<div class="map">
  <iframe title="Карта проезда: {{ d.clinic }}, {{ d.address.street }}" src="{{ d.map_widget }}" loading="lazy" referrerpolicy="no-referrer-when-downgrade"></iframe>
</div>
