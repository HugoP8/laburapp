import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/job.dart';
import '../screens/jobs/job_detail_screen.dart';

class JobCard extends StatelessWidget {
  final Job job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => JobDetailScreen(job: job),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (job.isUrgent) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'URGENTE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Text(
                                job.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.employerName,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(job.category),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getCategoryName(job.category),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                job.description,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      job.location,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getJobTypeName(job.jobType),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  if (job.salary != null) ...[
                    Icon(
                      Icons.attach_money,
                      size: 16,
                      color: Colors.green[600],
                    ),
                    Text(
                      '\$${NumberFormat('#,###').format(job.salary)} ${_getSalaryTypeName(job.salaryType)}',
                      style: TextStyle(
                        color: Colors.green[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ] else ...[
                    Text(
                      _getSalaryTypeName(job.salaryType),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
              if (job.deadline != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.event,
                      size: 16,
                      color: Colors.orange[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Hasta: ${DateFormat('dd/MM/yyyy').format(job.deadline!)}',
                      style: TextStyle(
                        color: Colors.orange[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(job.createdAt),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  if (job.applicationsCount > 0)
                    Text(
                      '${job.applicationsCount} aplicaciones',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(JobCategory category) {
    switch (category) {
      case JobCategory.construccion:
        return Colors.brown;
      case JobCategory.limpieza:
        return Colors.blue;
      case JobCategory.jardineria:
        return Colors.green;
      case JobCategory.plomeria:
        return Colors.cyan;
      case JobCategory.electricidad:
        return Colors.yellow[700]!;
      case JobCategory.pintura:
        return Colors.purple;
      case JobCategory.carpinteria:
        return Colors.deepOrange;
      case JobCategory.mecanica:
        return Colors.grey;
      case JobCategory.delivery:
        return Colors.red;
      case JobCategory.cuidado:
        return Colors.pink;
      case JobCategory.cocina:
        return Colors.orange;
      case JobCategory.seguridad:
        return Colors.indigo;
      case JobCategory.tecnologia:
        return Colors.teal;
      case JobCategory.otros:
        return Colors.blueGrey;
    }
  }

  String _getCategoryName(JobCategory category) {
    switch (category) {
      case JobCategory.construccion:
        return 'Construcción';
      case JobCategory.limpieza:
        return 'Limpieza';
      case JobCategory.jardineria:
        return 'Jardinería';
      case JobCategory.plomeria:
        return 'Plomería';
      case JobCategory.electricidad:
        return 'Electricidad';
      case JobCategory.pintura:
        return 'Pintura';
      case JobCategory.carpinteria:
        return 'Carpintería';
      case JobCategory.mecanica:
        return 'Mecánica';
      case JobCategory.delivery:
        return 'Delivery';
      case JobCategory.cuidado:
        return 'Cuidado';
      case JobCategory.cocina:
        return 'Cocina';
      case JobCategory.seguridad:
        return 'Seguridad';
      case JobCategory.tecnologia:
        return 'Tecnología';
      case JobCategory.otros:
        return 'Otros';
    }
  }

  String _getJobTypeName(JobType jobType) {
    switch (jobType) {
      case JobType.tiempo_completo:
        return 'Tiempo completo';
      case JobType.medio_tiempo:
        return 'Medio tiempo';
      case JobType.por_horas:
        return 'Por horas';
      case JobType.proyecto:
        return 'Proyecto';
      case JobType.emergencia:
        return 'Emergencia';
    }
  }

  String _getSalaryTypeName(SalaryType salaryType) {
    switch (salaryType) {
      case SalaryType.por_hora:
        return 'por hora';
      case SalaryType.por_dia:
        return 'por día';
      case SalaryType.por_proyecto:
        return 'por proyecto';
      case SalaryType.mensual:
        return 'mensual';
      case SalaryType.a_convenir:
        return 'A convenir';
    }
  }
}