ui_print "- Start customize.sh script"

VERSION=$(grep_prop version "$MODPATH/module.prop")
ui_print "- Installing Analytics Disabler $VERSION"

REPLACE=""

set_permissions() {
    ui_print "- Setting permissions for files in system/bin"
    set_perm_recursive "$MODPATH/system/bin" 0 2000 0755 0755 u:object_r:system_file:s0
}

set_permissions

ui_print "- End customize.sh script"
