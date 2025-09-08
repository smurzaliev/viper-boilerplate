## Requirements
- iOS 13.0+
- Xcode 14.0+

## Getting started
- [x] [Install Generamba](https://github.com/strongself/Generamba#installation), which also needs ruby 2.7.x with [rbenv](http://octopress.org/docs/setup/rbenv/)

## How to create new module
- Setup template `generamba template install`
- Use `generamba gen {ModuleName} viper`, if template outdated repeat step 1


## Project structure
- We use VIPER and generate classes with generamba. [Read](https://habr.com/ru/company/rambler_and_co/blog/276275/)
- Network Requests we don't use third party libs. We use great Apple native [URLSession](https://www.raywenderlich.com/3244963-urlsession-tutorial-getting-started)
- Package Manager is also Apple native [SPM](https://developer.apple.com/documentation/swift_packages/adding_package_dependencies_to_your_app)
- Dependency Manager is [Factory](https://github.com/hmlongco/Factory) ~> 2.1. It's better that Swinject because gives dependency missing errors on compile time and decreases our app speed by not overloading runtime.
- Schemes handled by config files under `/SupportingFiles/Configurations/` for Staging and Production flavors. (IN_PROGRESS)
- [SwiftGen](https://github.com/SwiftGen/SwiftGen) Strings/Colors/Assets. Helps for generating ready structs for Localizable/XCAssets/Colors Resources. Avoid getting any resource by name, use data only provided by enum.
