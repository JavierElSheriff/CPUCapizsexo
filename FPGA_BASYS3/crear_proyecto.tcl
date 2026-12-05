# Ejecutar con source desde la consola Tcl de Vivado.
set carpeta_placa [file dirname [file normalize [info script]]]
set carpeta_cpu [file dirname $carpeta_placa]
set carpeta_proyecto [file join $carpeta_placa vivado]
set nombre_proyecto CPU_BASYS3
set archivo_proyecto [file join $carpeta_proyecto ${nombre_proyecto}.xpr]

if {[file isfile $archivo_proyecto]} {
    open_project $archivo_proyecto
    return
}

# La placa usa su propio programa en una sola instancia de MEM_P.
set fuentes [list [file join $carpeta_placa programa MEM_P.vhd]]
foreach modulo {PC IR MAR MEM_D registros ALU REG_FLAGS UC_ROM UC CPU_UC PUERTOS_IO CPU_IO} {
    lappend fuentes [file join $carpeta_cpu $modulo ${modulo}.vhd]
}
lappend fuentes [file join $carpeta_placa CPU_BASYS3.vhd]
set restricciones [file join $carpeta_placa Basys3.xdc]

foreach archivo [concat $fuentes [list $restricciones]] {
    if {![file isfile $archivo]} {
        error "Falta el archivo $archivo"
    }
}

create_project $nombre_proyecto $carpeta_proyecto -part xc7a35tcpg236-1
set_property target_language VHDL [current_project]
add_files -fileset sources_1 -norecurse $fuentes
add_files -fileset constrs_1 -norecurse [list $restricciones]
set_property top CPU_BASYS3 [get_filesets sources_1]
update_compile_order -fileset sources_1
puts "Proyecto listo en $archivo_proyecto"
