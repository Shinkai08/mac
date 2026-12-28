#!/usr/bin/env python3
"""Generate Yunyi.xcodeproj for the macOS airline game."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP_SOURCES = sorted((ROOT / "Yunyi").rglob("*.swift"))
TEST_SOURCES = sorted((ROOT / "YunyiTests").rglob("*.swift"))


def uid(n: int) -> str:
    return f"{n:024X}"


def main() -> None:
    objects = []
    build_files = []
    file_refs = []
    app_source_builds = []
    test_source_builds = []

    next_id = 1

    def alloc() -> str:
        nonlocal next_id
        value = uid(next_id)
        next_id += 1
        return value

    app_file_ids = []
    for path in APP_SOURCES:
        file_id = alloc()
        build_id = alloc()
        rel = path.relative_to(ROOT / "Yunyi").as_posix()
        file_refs.append(
            f'\t\t{file_id} /* {path.name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {rel}; sourceTree = "<group>"; }};'
        )
        build_files.append(
            f"\t\t{build_id} /* {path.name} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_id} /* {path.name} */; }};"
        )
        app_source_builds.append(f"\t\t\t\t{build_id} /* {path.name} in Sources */,")
        app_file_ids.append(f"\t\t\t\t{file_id} /* {path.name} */,")

    test_file_ids = []
    for path in TEST_SOURCES:
        file_id = alloc()
        build_id = alloc()
        rel = path.relative_to(ROOT / "YunyiTests").as_posix()
        file_refs.append(
            f'\t\t{file_id} /* {path.name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {rel}; sourceTree = "<group>"; }};'
        )
        build_files.append(
            f"\t\t{build_id} /* {path.name} in Sources */ = {{isa = PBXBuildFile; fileRef = {file_id} /* {path.name} */; }};"
        )
        test_source_builds.append(f"\t\t\t\t{build_id} /* {path.name} in Sources */,")
        test_file_ids.append(f"\t\t\t\t{file_id} /* {path.name} */,")

    info_id = alloc()
    entitlements_id = alloc()
    app_product_id = alloc()
    test_product_id = alloc()
    app_group_id = alloc()
    test_group_id = alloc()
    root_group_id = alloc()
    app_sources_phase = alloc()
    test_sources_phase = alloc()
    app_frameworks_phase = alloc()
    test_frameworks_phase = alloc()
    app_resources_phase = alloc()
    app_target_id = alloc()
    test_target_id = alloc()
    project_id = alloc()
    app_config_list = alloc()
    test_config_list = alloc()
    project_config_list = alloc()
    app_debug = alloc()
    app_release = alloc()
    test_debug = alloc()
    test_release = alloc()
    project_debug = alloc()
    project_release = alloc()
    test_dependency = alloc()
    test_proxy = alloc()

    file_refs.extend(
        [
            f'\t\t{info_id} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; }};',
            f'\t\t{entitlements_id} /* Yunyi.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = Yunyi.entitlements; sourceTree = "<group>"; }};',
            f'\t\t{app_product_id} /* Yunyi.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = Yunyi.app; sourceTree = BUILT_PRODUCTS_DIR; }};',
            f'\t\t{test_product_id} /* YunyiTests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = YunyiTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};',
        ]
    )

    pbx = f"""// !$*UTF8*$!
{{
	archiveVersion = 1;
	classes = {{
	}};
	objectVersion = 56;
	objects = {{

/* Begin PBXBuildFile section */
{chr(10).join(build_files)}
/* End PBXBuildFile section */

/* Begin PBXContainerItemProxy section */
		{test_proxy} /* PBXContainerItemProxy */ = {{
			isa = PBXContainerItemProxy;
			containerPortal = {project_id} /* Project object */;
			proxyType = 1;
			remoteGlobalIDString = {app_target_id};
			remoteInfo = Yunyi;
		}};
/* End PBXContainerItemProxy section */

/* Begin PBXFileReference section */
{chr(10).join(file_refs)}
/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
		{app_frameworks_phase} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{test_frameworks_phase} /* Frameworks */ = {{
			isa = PBXFrameworksBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
		{root_group_id} = {{
			isa = PBXGroup;
			children = (
				{app_group_id} /* Yunyi */,
				{test_group_id} /* YunyiTests */,
				{app_product_id} /* Yunyi.app */,
				{test_product_id} /* YunyiTests.xctest */,
			);
			sourceTree = "<group>";
		}};
		{app_group_id} /* Yunyi */ = {{
			isa = PBXGroup;
			children = (
{chr(10).join(app_file_ids)}
				{info_id} /* Info.plist */,
				{entitlements_id} /* Yunyi.entitlements */,
			);
			path = Yunyi;
			sourceTree = "<group>";
		}};
		{test_group_id} /* YunyiTests */ = {{
			isa = PBXGroup;
			children = (
{chr(10).join(test_file_ids)}
			);
			path = YunyiTests;
			sourceTree = "<group>";
		}};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
		{app_target_id} /* Yunyi */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {app_config_list} /* Build configuration list for PBXNativeTarget "Yunyi" */;
			buildPhases = (
				{app_sources_phase} /* Sources */,
				{app_frameworks_phase} /* Frameworks */,
				{app_resources_phase} /* Resources */,
			);
			buildRules = (
			);
			dependencies = (
			);
			name = Yunyi;
			productName = Yunyi;
			productReference = {app_product_id} /* Yunyi.app */;
			productType = "com.apple.product-type.application";
		}};
		{test_target_id} /* YunyiTests */ = {{
			isa = PBXNativeTarget;
			buildConfigurationList = {test_config_list} /* Build configuration list for PBXNativeTarget "YunyiTests" */;
			buildPhases = (
				{test_sources_phase} /* Sources */,
				{test_frameworks_phase} /* Frameworks */,
			);
			buildRules = (
			);
			dependencies = (
				{test_dependency} /* PBXTargetDependency */,
			);
			name = YunyiTests;
			productName = YunyiTests;
			productReference = {test_product_id} /* YunyiTests.xctest */;
			productType = "com.apple.product-type.bundle.unit-test";
		}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
		{project_id} /* Project object */ = {{
			isa = PBXProject;
			attributes = {{
				BuildIndependentTargetsInParallel = 1;
				LastSwiftUpdateCheck = 2700;
				LastUpgradeCheck = 2700;
			}};
			buildConfigurationList = {project_config_list} /* Build configuration list for PBXProject "Yunyi" */;
			compatibilityVersion = "Xcode 14.0";
			developmentRegion = "zh-Hans";
			hasScannedForEncodings = 0;
			knownRegions = (
				"zh-Hans",
				en,
				Base,
			);
			mainGroup = {root_group_id};
			productRefGroup = {root_group_id};
			projectDirPath = "";
			projectRoot = "";
			targets = (
				{app_target_id} /* Yunyi */,
				{test_target_id} /* YunyiTests */,
			);
		}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
		{app_resources_phase} /* Resources */ = {{
			isa = PBXResourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
		{app_sources_phase} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{chr(10).join(app_source_builds)}
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
		{test_sources_phase} /* Sources */ = {{
			isa = PBXSourcesBuildPhase;
			buildActionMask = 2147483647;
			files = (
{chr(10).join(test_source_builds)}
			);
			runOnlyForDeploymentPostprocessing = 0;
		}};
/* End PBXSourcesBuildPhase section */

/* Begin PBXTargetDependency section */
		{test_dependency} /* PBXTargetDependency */ = {{
			isa = PBXTargetDependency;
			target = {app_target_id} /* Yunyi */;
			targetProxy = {test_proxy} /* PBXContainerItemProxy */;
		}};
/* End PBXTargetDependency section */

/* Begin XCBuildConfiguration section */
		{project_debug} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_TESTABILITY = YES;
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = macosx;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
				SWIFT_VERSION = 5.0;
			}};
			name = Debug;
		}};
		{project_release} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				ALWAYS_SEARCH_USER_PATHS = NO;
				CLANG_ENABLE_MODULES = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				SDKROOT = macosx;
				SWIFT_COMPILATION_MODE = wholemodule;
				SWIFT_VERSION = 5.0;
			}};
			name = Release;
		}};
		{app_debug} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = Yunyi/Yunyi.entitlements;
				CODE_SIGN_IDENTITY = "-";
				CODE_SIGN_STYLE = Manual;
				COMBINE_HIDPI_IMAGES = YES;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_APP_SANDBOX = YES;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = Yunyi/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/../Frameworks",
				);
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = studio.yunyi.airline;
				PRODUCT_NAME = Yunyi;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
			}};
			name = Debug;
		}};
		{app_release} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				CODE_SIGN_ENTITLEMENTS = Yunyi/Yunyi.entitlements;
				CODE_SIGN_IDENTITY = "-";
				CODE_SIGN_STYLE = Manual;
				COMBINE_HIDPI_IMAGES = YES;
				CURRENT_PROJECT_VERSION = 1;
				ENABLE_APP_SANDBOX = YES;
				GENERATE_INFOPLIST_FILE = NO;
				INFOPLIST_FILE = Yunyi/Info.plist;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/../Frameworks",
				);
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				MARKETING_VERSION = 0.1.0;
				PRODUCT_BUNDLE_IDENTIFIER = studio.yunyi.airline;
				PRODUCT_NAME = Yunyi;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
			}};
			name = Release;
		}};
		{test_debug} /* Debug */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_IDENTITY = "-";
				CODE_SIGN_STYLE = Manual;
				GENERATE_INFOPLIST_FILE = YES;
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				PRODUCT_BUNDLE_IDENTIFIER = studio.yunyi.airline.tests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_VERSION = 5.0;
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/Yunyi.app/Contents/MacOS/Yunyi";
			}};
			name = Debug;
		}};
		{test_release} /* Release */ = {{
			isa = XCBuildConfiguration;
			buildSettings = {{
				BUNDLE_LOADER = "$(TEST_HOST)";
				CODE_SIGN_IDENTITY = "-";
				CODE_SIGN_STYLE = Manual;
				GENERATE_INFOPLIST_FILE = YES;
				MACOSX_DEPLOYMENT_TARGET = 14.0;
				PRODUCT_BUNDLE_IDENTIFIER = studio.yunyi.airline.tests;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SWIFT_VERSION = 5.0;
				TEST_HOST = "$(BUILT_PRODUCTS_DIR)/Yunyi.app/Contents/MacOS/Yunyi";
			}};
			name = Release;
		}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
		{project_config_list} /* Build configuration list for PBXProject "Yunyi" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{project_debug} /* Debug */,
				{project_release} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		{app_config_list} /* Build configuration list for PBXNativeTarget "Yunyi" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{app_debug} /* Debug */,
				{app_release} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
		{test_config_list} /* Build configuration list for PBXNativeTarget "YunyiTests" */ = {{
			isa = XCConfigurationList;
			buildConfigurations = (
				{test_debug} /* Debug */,
				{test_release} /* Release */,
			);
			defaultConfigurationIsVisible = 0;
			defaultConfigurationName = Release;
		}};
/* End XCConfigurationList section */
	}};
	rootObject = {project_id} /* Project object */;
}}
"""

    project = ROOT / "Yunyi.xcodeproj"
    project.mkdir(exist_ok=True)
    (project / "project.pbxproj").write_text(pbx)
    scheme_dir = project / "xcshareddata" / "xcschemes"
    scheme_dir.mkdir(parents=True, exist_ok=True)
    (scheme_dir / "Yunyi.xcscheme").write_text(
        f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion = "2700" version = "1.7">
   <BuildAction parallelizeBuildables = "YES" buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "YES" buildForProfiling = "YES" buildForArchiving = "YES" buildForAnalyzing = "YES">
            <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{app_target_id}" BuildableName = "Yunyi.app" BlueprintName = "Yunyi" ReferencedContainer = "container:Yunyi.xcodeproj"/>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference skipped = "NO">
            <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{test_target_id}" BuildableName = "YunyiTests.xctest" BlueprintName = "YunyiTests" ReferencedContainer = "container:Yunyi.xcodeproj"/>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle = "0" useCustomWorkingDirectory = "NO" ignoresPersistentStateOnLaunch = "NO" debugDocumentVersioning = "YES" debugServiceExtension = "internal" allowLocationSimulation = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{app_target_id}" BuildableName = "Yunyi.app" BlueprintName = "Yunyi" ReferencedContainer = "container:Yunyi.xcodeproj"/>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction buildConfiguration = "Release" shouldUseLaunchSchemeArgsEnv = "YES" savedToolIdentifier = "" useCustomWorkingDirectory = "NO" debugDocumentVersioning = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{app_target_id}" BuildableName = "Yunyi.app" BlueprintName = "Yunyi" ReferencedContainer = "container:Yunyi.xcodeproj"/>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction buildConfiguration = "Debug"/>
   <ArchiveAction buildConfiguration = "Release" revealArchiveInOrganizer = "YES"/>
</Scheme>
"""
    )
    print(f"Wrote {project}")


if __name__ == "__main__":
    main()
