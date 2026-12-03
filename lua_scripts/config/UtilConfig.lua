local LazyBootAccelerator=package.loaded["bootstrap.LazyBootAccelerator"]
or package.loaded["bootstrap/LazyBootAccelerator"]
or require("bootstrap.LazyBootAccelerator")
LazyBootAccelerator.registerBatch({
{"mod","util","utils.Util",false},
{"ins","localDataManager","game.manager.LocalDataManager",false},
{"mod","mathUtil","utils.MathUtil",false},
{"mod","timeUtil","utils.TimeUtil",false},
{"mod","richTextUtil","utils.RichTextUtil",false},
{"mod","platformUtil","utils.PlatformUtil",false},
{"mod","nativeUtil","utils.NativeUtil",false},
{"mod","recordUtil","utils.RecordUtil",false},
{"mod","maskUtil","utils.MaskUtil",false},
{"mod","stringUtil","utils.StringUtil",false},
{"mod","SDKUtil","utils.SDKUtil",false},
{"mod","bezierGrainUtil","utils.BezierGrainUtil",false},
{"mod","uiEffectUtil","ui.UIEffectUtil",false},
{"mod","shaderBlurUtil","utils.ShaderBlurUtil",false},
{"mod","numberUtil","utils.NumberUtil",false},
{"mod","attrUtil","utils.AttrUtil",false},
{"mod","selfAdaptationBgUtil","utils.SelfAdaptationBgUtil",false},
{"mod","selfAdaptationJsonUIUtil","utils.SelfAdaptationJsonUIUtil",false},
{"mod","collisionUtil","ui.tiledMap.CollisionUtil",false},
{"mod","tiledUtil","ui.tiledMap.TiledUtil",false},
{"mod","astarUtil","ui.tiledMap.AStarUtil",false},
})
