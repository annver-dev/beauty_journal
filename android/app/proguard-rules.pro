## Keep StAX API referenced by Apache Tika
-keep class javax.xml.stream.** { *; }
-dontwarn javax.xml.stream.**

## Keep Apache Tika classes that file_picker may reference
-keep class org.apache.tika.** { *; }
-dontwarn org.apache.tika.**

## Be lenient with Woodstox/StAX2 if present
-dontwarn org.codehaus.stax2.**
-dontwarn com.fasterxml.**

