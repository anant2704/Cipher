# Makefile for Flutter app

# Default target
.PHONY: all
all: run

# Clean the project
.PHONY: clean
clean:
	flutter clean

# Get dependencies
.PHONY: get
get:
	flutter pub get

# Run code generator
.PHONY: build_runner
build_runner:
	flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
.PHONY: run
run: clean get build_runner
	flutter run
