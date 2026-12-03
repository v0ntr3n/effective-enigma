local LazyBootAccelerator=package.loaded["bootstrap.LazyBootAccelerator"]
or package.loaded["bootstrap/LazyBootAccelerator"]
or require("bootstrap.LazyBootAccelerator")
LazyBootAccelerator.registerBatch({
{"mod","baseJsonUI","ui.BaseJsonUI",false},
{"mod","baseNumberImage","ui.BaseNumberImage",false},
{"mod","baseJsonScene","ui.BaseJsonScene",false},
{"ins","priceIconFactory","ui.PriceIconFactory",false},
{"mod","alertSuspend","ui.AlertSuspend",false},
{"mod","waitLayer","ui.WaitLayer",false},
{"mod","shadeAdapter","ui.ShadeAdapter",false},
{"mod","alertTitleRichText","ui.AlertTitleRichTextPanel",false},
{"mod","fcChangeMotionItem","ui.FcChangeMotionItem",false},
{"mod","uiLang","ui.UILang",false},
})
