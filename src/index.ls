module.exports =
  pkg:
    name: \@makeform/date
    extend: name: \@makeform/common
    host: name: \@grantdash/composer
    i18n:
      en:
        config: time: enabled: name: "Enable Time", desc: "User will be able to choose time if enabled"
      "zh-TW":
        config: time: enabled: name: "啟用時間", desc: "啟用時，用戶將能選取時間"
    dependencies: [
      {name: "dayjs", path: "dayjs.min.js"}
      {name: "lddatetimepicker"}
      {name: "lddatetimepicker", path: "index.min.css", type: \css, global: true}
    ]
  init: (opt) ->
    opt.pubsub.on \inited, (o = {}) ~> @ <<< o
    opt.pubsub.fire \subinit, mod: mod.call @, opt
  client: ->
    meta: config:
      time: enabled: type: \boolean, name: \config.time.enabled.name, desc: \config.time.enabled.desc
    render: ~> @lc.view.render!

mod = ({root, ctx, data, parent, t, i18n}) ->
  {ldview,lddatetimepicker} = ctx
  @lc = lc = {}
  hitf = ~> @hitf
  config: time: enabled: type: \boolean # TODO do we still need this?
  init: ->
    @on \change, ~> lc.view.render <[input content]>
    @on \meta, (m) ->
      [c, time] = [lc.picker.config!, !!m?config?time?enabled]
      # don't set it again if time cfg is the same, especially value may trigger form change event,
      # which may cause form to be rendered prematurely
      if !!c?time?enabled == time => return
      lc.picker.config {time}
      lc.picker.value lc.picker.value!
    handler = ({node}) ~> @value node.value
    lc.view = view = new ldview do
      root: root
      action:
        input: input: handler
        change: input: handler
      init: input: ({node}) ~>
        lc.picker = picker = new lddatetimepicker {
          host: node
          time: !!hitf!get!config?time?enabled
        }
        picker.on \change, -> handler({node})
      handler:
        content: ({node}) ~> if @is-empty! => 'n/a' else node.innerText = @content!
        input: ({node}) ~>
          node.value = (@value! or '')
          readonly = !!@mod.info.meta.readonly
          if readonly => node.setAttribute \readonly, true
          else node.removeAttribute \readonly
          node.classList.toggle \is-invalid, @status! == 2
          if @mod.info.config.placeholder => node.setAttribute \placeholder, @mod.info.config.placeholder
          else node.removeAttribute \placeholder

  render: -> lc.view.render!

