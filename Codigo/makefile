SHELL := bash
 
# Roda Flutter no Chrome
flutter_web:
	flutter run -d chrome
 
# Roda o backend Node
backend:
	cd lib/tts-backend && npm install && npm start
 
# Roda tudo em paralelo
run:
	make -j2 flutter_web backend 