# ONNX Runtime ruft seine Java-Klassen (TensorInfo, OnnxTensor, OrtException …)
# aus dem nativen Code per JNI auf. R8 sieht diese Aufrufe nicht und würde die
# Klassen entfernen oder umbenennen – die App stürzt dann bei der ersten
# Texterkennung ab („ClassNotFoundException: ai.onnxruntime.TensorInfo“).
# Die Bibliothek bringt keine eigenen Keep-Regeln mit.
-keep class ai.onnxruntime.** { *; }
