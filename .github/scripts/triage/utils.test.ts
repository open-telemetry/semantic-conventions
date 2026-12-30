import assert from 'node:assert/strict';
import { test } from 'node:test';
import { getActiveAreasWithCodeOwners, getChangedAreasWithoutOwners, type Area } from './utils.ts';

const areas: Area[] = [
    {
        name: 'Logs and Events',
        owner: [{ name: 'Log Approvers', github: 'semconv-log-approvers' }],
        project: 'N/A',
        board: 'N/A',
        labels: ['area:exception', 'area:log'],
        status: ['active'],
    },
    {
        name: 'Database',
        owner: [{ name: 'Database Approvers', github: 'semconv-db-approvers' }],
        project: 'N/A',
        board: 'N/A',
        labels: ['area:db'],
        status: ['inactive'],
    },
];

const areaOwnersMap = getActiveAreasWithCodeOwners(areas);

test('recognizes the exceptions directory as the exception area', () => {
    assert.deepEqual(getChangedAreasWithoutOwners(['model/exceptions'], areaOwnersMap), []);
});

test('continues to recognize directories that match their area labels', () => {
    assert.deepEqual(getChangedAreasWithoutOwners(['model/log'], areaOwnersMap), []);
});

test('reports inactive and unknown directories alongside active exceptions', () => {
    assert.deepEqual(
        getChangedAreasWithoutOwners(['model/exceptions', 'model/db', 'model/unknown'], areaOwnersMap),
        ['db', 'unknown'],
    );
});

test('reports exceptions when the exception area is inactive', () => {
    const inactiveAreas = areas.map(area => ({ ...area, status: ['inactive'] }));
    assert.deepEqual(
        getChangedAreasWithoutOwners(['model/exceptions'], getActiveAreasWithCodeOwners(inactiveAreas)),
        ['exceptions'],
    );
});
