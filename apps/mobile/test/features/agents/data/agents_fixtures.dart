const sourceUrlJson = {
  'id': 's1',
  'type': 'URL',
  'status': 'PENDING',
  'fileName': null,
  'sizeBytes': null,
  'url': 'https://docs.ejemplo.com/guia',
  'createdAt': '2026-11-30T10:00:00.000Z',
};

const sourceFileJson = {
  'id': 's2',
  'type': 'FILE',
  'status': 'PENDING',
  'fileName': 'Catálogo.pdf',
  'sizeBytes': 2048,
  'url': null,
  'createdAt': '2026-11-30T11:00:00.000Z',
};

const agentSummaryJson = {
  'id': 'a1',
  'name': 'Tienda Natural',
  'description': 'Catálogo 2026',
  'status': 'DRAFT',
  'sourceCount': 2,
  'updatedAt': '2026-11-30T12:00:00.000Z',
};

const agentDetailJson = {
  ...agentSummaryJson,
  'createdAt': '2026-11-30T09:00:00.000Z',
  'sources': [sourceFileJson, sourceUrlJson],
};
