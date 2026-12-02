use ferroui_build::{Build, TypeSystem, XamlGroup};
fn main() {
    println!("cargo:rerun-if-changed=ui/Editor.xaml");
    Build::from_env()
        .type_system(TypeSystem::Model)
        .compile_group(
            XamlGroup::new("compiled_xaml")
                .documents(&[("ui/Editor.xaml", include_str!("ui/Editor.xaml"))]),
        )
        // The units of the Fluent theme the editor needs (FerroUI/docs/apps.md, section 2): the
        // table `app.rs` constructs the theme with, from the document and the sources of the crate.
        .theme("FluentTheme")
        .run();
}
