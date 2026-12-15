{{--
  Chip (asset tags, port tags). Optional slot "remove" renders a trailing button.
  Keep in sync with the chip built in JS by createTagChip (iframes/_scripts), palette included.

  tone="auto" picks a stable color from the text: "nginx" is always the same hue.

  <x-ui.tag tone="auto">nginx</x-ui.tag>
--}}
@props([
  'tone' => 'neutral', // neutral | auto
])

@php
  $color = $tone === 'auto'
    ? tag_hue(strip_tags($slot))
    : 'ui:bg-slate-100 ui:text-slate-700';
@endphp

<span {{ $attributes->merge(['class' => "ui:inline-flex ui:items-center ui:gap-1 ui:rounded-md ui:px-2 ui:py-0.5 ui:text-xs ui:font-medium $color"]) }}>
  <span>{{ $slot }}</span>
  {{ $remove ?? '' }}
</span>
