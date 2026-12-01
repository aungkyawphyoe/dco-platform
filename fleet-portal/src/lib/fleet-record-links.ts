export function workOrderHref(vehicleId: string, orderId: string) {
  return `/work-orders?vehicle=${encodeURIComponent(vehicleId)}#order-${encodeURIComponent(orderId)}`;
}

export function vehicleServiceHref(vehicleId: string, serviceId: string) {
  return `/vehicles/${encodeURIComponent(vehicleId)}?tab=service&record=${encodeURIComponent(serviceId)}#service-${encodeURIComponent(serviceId)}`;
}
