"""Excel export utilities"""
import os
from io import BytesIO
from datetime import datetime
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.drawing.image import Image as XLImage
from PIL import Image


def export_reportes_to_excel(reportes):
    """Export reportes to Excel with images"""
    wb = Workbook()
    ws = wb.active
    ws.title = "Reportes"
    
    # Styles
    header_fill = PatternFill(start_color="2C3E50", end_color="2C3E50", fill_type="solid")
    header_font = Font(bold=True, color="FFFFFF", size=11)
    border = Border(
        left=Side(style='thin', color='CCCCCC'),
        right=Side(style='thin', color='CCCCCC'),
        top=Side(style='thin', color='CCCCCC'),
        bottom=Side(style='thin', color='CCCCCC')
    )
    
    # Headers (updated for new database structure)
    headers = [
        'ID', 'Código', 'Fecha Inicio', 'Área Reportante', 'Fecha Ejecución',
        'Ubicación', 'Descripción', 'Riesgo', 'Descripción Tipo',
        'Acción', 'Personal Responsable', 'Estado', 'Área Responsable',
        'Evidencia', 'Levantamiento'
    ]
    
    # Write headers
    for col, header in enumerate(headers, start=1):
        cell = ws.cell(row=1, column=col, value=header)
        cell.fill = header_fill
        cell.font = header_font
        cell.alignment = Alignment(horizontal='center', vertical='center', wrap_text=True)
        cell.border = border
    
    ws.row_dimensions[1].height = 30
    
    # Write data (updated field names for new database structure)
    for row_idx, reporte in enumerate(reportes, start=2):
        # Text data with alignment
        ws.cell(row=row_idx, column=1, value=reporte['idRegistro']).border = border
        ws.cell(row=row_idx, column=1).alignment = Alignment(horizontal='center', vertical='center')
        
        ws.cell(row=row_idx, column=2, value=reporte['Codigo']).border = border
        ws.cell(row=row_idx, column=2).alignment = Alignment(horizontal='center', vertical='center')
        
        ws.cell(row=row_idx, column=3, value=str(reporte['FechaInicio']) if reporte['FechaInicio'] else '').border = border
        ws.cell(row=row_idx, column=3).alignment = Alignment(horizontal='center', vertical='center')
        
        ws.cell(row=row_idx, column=4, value=reporte['AreaReportante']).border = border
        ws.cell(row=row_idx, column=4).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        
        ws.cell(row=row_idx, column=5, value=str(reporte['FechaEjecucion']) if reporte['FechaEjecucion'] else '').border = border
        ws.cell(row=row_idx, column=5).alignment = Alignment(horizontal='center', vertical='center')
        
        ws.cell(row=row_idx, column=6, value=reporte['Ubicacion']).border = border
        ws.cell(row=row_idx, column=6).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        
        ws.cell(row=row_idx, column=7, value=reporte['Descripcion']).border = border
        ws.cell(row=row_idx, column=7).alignment = Alignment(horizontal='left', vertical='top', wrap_text=True)
        
        ws.cell(row=row_idx, column=8, value=reporte['Riesgo']).border = border
        ws.cell(row=row_idx, column=8).alignment = Alignment(horizontal='center', vertical='center')
        
        ws.cell(row=row_idx, column=9, value=reporte['DescripcionTipo']).border = border
        ws.cell(row=row_idx, column=9).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        
        ws.cell(row=row_idx, column=10, value=reporte['Accion']).border = border
        ws.cell(row=row_idx, column=10).alignment = Alignment(horizontal='left', vertical='top', wrap_text=True)
        
        ws.cell(row=row_idx, column=11, value=reporte['PersonalResponsable']).border = border
        ws.cell(row=row_idx, column=11).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        
        # Estado con color
        estado_cell = ws.cell(row=row_idx, column=12, value=reporte['Estado'])
        estado_cell.border = border
        estado_cell.alignment = Alignment(horizontal='center', vertical='center')
        estado_cell.font = Font(bold=True, size=10)
        
        # Aplicar color según estado
        estado = reporte['Estado']
        if estado == 'CULMINADO':
            estado_cell.fill = PatternFill(start_color="D4EDDA", end_color="D4EDDA", fill_type="solid")
            estado_cell.font = Font(bold=True, size=10, color="155724")
        elif estado == 'PROCESO':
            estado_cell.fill = PatternFill(start_color="CCE5FF", end_color="CCE5FF", fill_type="solid")
            estado_cell.font = Font(bold=True, size=10, color="004085")
        elif estado == 'PENDIENTE':
            estado_cell.fill = PatternFill(start_color="FFF3CD", end_color="FFF3CD", fill_type="solid")
            estado_cell.font = Font(bold=True, size=10, color="856404")
        
        ws.cell(row=row_idx, column=13, value=reporte['AreaResponsable']).border = border
        ws.cell(row=row_idx, column=13).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        
        # Altura de fila para imágenes
        ws.row_dimensions[row_idx].height = 80
        
        # Add images
        _add_image_to_cell(ws, reporte['Evidencia'], row_idx, 14)
        _add_image_to_cell(ws, reporte['EvidenciaLevantamiento'], row_idx, 15)
    
    # Adjust column widths (updated for new structure)
    column_widths = [6, 15, 12, 18, 15, 30, 35, 8, 25, 35, 20, 12, 18, 15, 15]
    for col, width in enumerate(column_widths, start=1):
        ws.column_dimensions[ws.cell(row=1, column=col).column_letter].width = width
    
    # Freeze first row
    ws.freeze_panes = 'A2'
    
    # Save to memory
    output = BytesIO()
    wb.save(output)
    output.seek(0)
    
    return output


def _add_image_to_cell(ws, image_path, row, col):
    """Add an image to a specific cell"""
    if not image_path:
        ws.cell(row=row, column=col, value='Sin imagen')
        return
    
    # Construir la ruta correcta - image_path ya viene como 'uploads/filename.jpg'
    # Si viene solo el nombre del archivo, agregar 'uploads/'
    if not image_path.startswith('uploads/'):
        img_path = os.path.join('static', 'uploads', image_path)
    else:
        img_path = os.path.join('static', image_path)
    
    if not os.path.exists(img_path):
        ws.cell(row=row, column=col, value='No encontrada')
        return
    
    try:
        img = Image.open(img_path)
        img.thumbnail((100, 100))
        
        img_buffer = BytesIO()
        img.save(img_buffer, format='PNG')
        img_buffer.seek(0)
        
        xl_img = XLImage(img_buffer)
        xl_img.width = 100
        xl_img.height = 100
        
        # Get column letter
        from openpyxl.utils import get_column_letter
        cell_ref = f'{get_column_letter(col)}{row}'
        ws.add_image(xl_img, cell_ref)
    except Exception as e:
        ws.cell(row=row, column=col, value=f'Error: {str(e)}')
